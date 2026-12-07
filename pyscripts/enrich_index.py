#!/usr/bin/env python
"""Enrich TEI indices with relations and their directly related PMB entities."""

import argparse
from contextlib import closing
from copy import deepcopy
from pathlib import Path
import re
import shutil
import tempfile
from urllib.error import HTTPError
from urllib.request import urlopen

import lxml.etree as ET

TEI_NS = "http://www.tei-c.org/ns/1.0"
XML_NS = "http://www.w3.org/XML/1998/namespace"
XML_ID = f"{{{XML_NS}}}id"
NS = {"tei": TEI_NS}
RELATION_ONLY = "#relation-only"
PMB_IDNO = re.compile(r"^https?://pmb\.acdh\.oeaw\.ac\.at/entity/(\d+)/?$")
INDICES = {
    "person": ("listperson.xml", "listPerson", "person"),
    "place": ("listplace.xml", "listPlace", "place"),
    "work": ("listbibl.xml", "listBibl", "bibl"),
    "institution": ("listorg.xml", "listOrg", "org"),
    "event": ("listevent.xml", "listEvent", "event"),
}
PMB_EXPORT = "https://pmb.acdh.oeaw.ac.at/media/"
PMB_INDIVIDUAL_TEI = "https://pmb.acdh.oeaw.ac.at/apis/tei/"


def normalize_id(value):
    """Normalize IDs such as '#123', '#pmb123' or 'pmb123' to '123'."""
    normalized = value.strip().lstrip("#")
    if normalized.startswith("pmb"):
        normalized = normalized[3:]
    return normalized


def parse_relation_ids(rel, attr_name):
    return {normalize_id(value) for value in rel.get(attr_name, "").split()}


def relation_signature(rel):
    return ET.tostring(rel, method="c14n", exclusive=True, with_comments=False)


def ensure_list_relation(entity):
    list_rel = entity.find(f"{{{TEI_NS}}}listRelation")
    if list_rel is None:
        list_rel = ET.SubElement(entity, f"{{{TEI_NS}}}listRelation")
    return list_rel


def relation_types(rel):
    relation_type = rel.get("type", "")
    matches = [
        (active, passive)
        for active in INDICES
        for passive in INDICES
        if active + passive == relation_type
    ]
    if len(matches) != 1:
        raise ValueError(f"Unknown relation type {relation_type!r}")
    return matches[0]


def source_ids(entity):
    """Return PMB IDs represented by an entity in a PMB export."""
    result = set()
    xml_id = entity.get(XML_ID, "")
    if "__" in xml_id:
        result.add(xml_id.rsplit("__", 1)[1])
    for idno in entity.findall(f"{{{TEI_NS}}}idno"):
        if idno.get("subtype") == "pmb":
            match = PMB_IDNO.fullmatch((idno.text or "").strip())
            if match:
                result.add(match.group(1))
    return result


def export_entities(path, container_name, entity_name):
    with path.open("rb") as source:
        for _, entity in ET.iterparse(source, events=("end",), tag=f"{{{TEI_NS}}}{entity_name}"):
            parent = entity.getparent()
            if (
                parent is not None
                and parent.tag == f"{{{TEI_NS}}}{container_name}"
                and parent.getparent() is not None
                and parent.getparent().tag == f"{{{TEI_NS}}}body"
            ):
                yield entity
                entity.clear()
                while entity.getprevious() is not None:
                    del parent[0]


def individual_entity(kind, entity_name, entity_id):
    """Fetch an entity missing from the bulk export as namespace-qualified TEI."""
    url = f"{PMB_INDIVIDUAL_TEI}{kind}/{entity_id}"
    try:
        with urlopen(url, timeout=60) as response:
            entity = ET.parse(response, ET.XMLParser(resolve_entities=False, no_network=True)).getroot()
    except HTTPError as exc:
        if exc.code == 404:
            raise ValueError(f"PMB {kind} {entity_id} not found in bulk or individual TEI export") from exc
        raise

    if entity.tag == entity_name:
        for element in entity.iter():
            if isinstance(element.tag, str) and not element.tag.startswith("{"):
                element.tag = f"{{{TEI_NS}}}{element.tag}"
    if entity.tag != f"{{{TEI_NS}}}{entity_name}" or entity_id not in source_ids(entity):
        raise ValueError(f"Invalid individual PMB TEI export for {kind} {entity_id}")
    return entity


def canonicalize_relation(rel, entities):
    for attr in ("active", "passive"):
        values = rel.get(attr)
        if values is None:
            continue
        rewritten = []
        for value in values.split():
            entity_id = normalize_id(value)
            entity = entities.get(entity_id)
            canonical = normalize_id(entity.get(XML_ID)) if entity is not None else entity_id
            rewritten.append(f"#{canonical}" if canonical != entity_id else value)
        rel.set(attr, " ".join(rewritten))


def enrich_indices(relations_file, indices_dir, output_overrides=None):
    """Enrich all indices, expanding only from entries not marked relation-only."""
    indices_dir = Path(indices_dir)
    output_overrides = output_overrides or {}
    documents = {}
    containers = {}
    entities = {}
    original_ids = set()

    for kind, (filename, container_name, entity_name) in INDICES.items():
        doc = ET.parse(str(indices_dir / filename))
        matches = doc.xpath(f"//tei:{container_name}", namespaces=NS)
        if len(matches) != 1:
            raise ValueError(f"{filename} must contain exactly one {container_name}")
        documents[kind] = doc
        containers[kind] = matches[0]
        for entity in matches[0].findall(f"{{{TEI_NS}}}{entity_name}"):
            xml_id = entity.get(XML_ID)
            if not xml_id:
                continue
            entity_id = normalize_id(xml_id)
            if entity_id in entities:
                raise ValueError(f"Duplicate indexed entity ID: {entity_id}")
            entities[entity_id] = entity
            if RELATION_ONLY not in entity.get("ana", "").split():
                original_ids.add(entity_id)

    def add_entity(kind, entity, aliases):
        indexed = {entities[alias] for alias in aliases if alias in entities}
        if len(indexed) > 1:
            raise ValueError(f"PMB aliases refer to multiple indexed entities: {sorted(aliases)}")
        if indexed:
            new_entity = indexed.pop()
            if new_entity.getparent() is not containers[kind]:
                raise ValueError(f"Entity ID occurs in multiple indices: {sorted(aliases)}")
        else:
            canonical = str(min(int(alias) for alias in aliases))
            new_entity = deepcopy(entity)
            new_entity.set(XML_ID, f"pmb{canonical}")
            new_entity.set("ana", " ".join(
                [token for token in new_entity.get("ana", "").split() if token != RELATION_ONLY]
                + [RELATION_ONLY]
            ))
            for relation_list in new_entity.findall(f"{{{TEI_NS}}}listRelation"):
                new_entity.remove(relation_list)
            containers[kind].append(new_entity)
        for alias in aliases:
            entities[alias] = new_entity

    with tempfile.TemporaryDirectory(prefix="pmb-indices-") as temp_dir:
        exports = {}
        for kind, (filename, container_name, entity_name) in INDICES.items():
            path = Path(temp_dir) / filename
            with urlopen(PMB_EXPORT + filename, timeout=60) as response, path.open("wb") as target:
                shutil.copyfileobj(response, target)
            exports[kind] = path
            for entity in export_entities(path, container_name, entity_name):
                aliases = source_ids(entity)
                indexed = {entities[alias] for alias in aliases if alias in entities}
                if len(indexed) > 1:
                    raise ValueError(f"PMB aliases refer to multiple indexed entities: {sorted(aliases)}")
                if indexed:
                    indexed_entity = indexed.pop()
                    for alias in aliases:
                        entities[alias] = indexed_entity
                    if RELATION_ONLY not in indexed_entity.get("ana", "").split():
                        original_ids.update(aliases)

        relevant = []
        missing = {kind: set() for kind in INDICES}
        for _, rel in ET.iterparse(str(relations_file), events=("end",), tag=f"{{{TEI_NS}}}relation"):
            active = parse_relation_ids(rel, "active")
            passive = parse_relation_ids(rel, "passive")
            if original_ids.intersection(active | passive):
                active_type, passive_type = relation_types(rel)
                relevant.append((deepcopy(rel), active | passive))
                for kind, ids in ((active_type, active), (passive_type, passive)):
                    missing[kind].update(entity_id for entity_id in ids if entity_id not in entities)
            rel.clear()
            while rel.getprevious() is not None:
                del rel.getparent()[0]

        for kind, needed in missing.items():
            if not needed:
                continue
            filename, container_name, entity_name = INDICES[kind]
            with closing(export_entities(exports[kind], container_name, entity_name)) as source:
                for entity in source:
                    aliases = source_ids(entity)
                    if aliases & needed:
                        add_entity(kind, entity, aliases)
                        needed.difference_update(aliases)
                    if not needed:
                        break
            for entity_id in sorted(needed.copy()):
                if entity_id not in needed:
                    continue
                entity = individual_entity(kind, entity_name, entity_id)
                aliases = source_ids(entity)
                add_entity(kind, entity, aliases)
                needed.difference_update(aliases)

    signatures = {}
    appended = 0
    for entity in set(entities.values()):
        list_rel = entity.find(f"{{{TEI_NS}}}listRelation")
        if list_rel is not None:
            for rel in list_rel.findall(f"{{{TEI_NS}}}relation"):
                canonicalize_relation(rel, entities)
    for rel, target_ids in relevant:
        canonicalize_relation(rel, entities)
        signature = relation_signature(rel)
        for entity in {entities[target_id] for target_id in target_ids}:
            list_rel = ensure_list_relation(entity)
            if list_rel not in signatures:
                signatures[list_rel] = {
                    relation_signature(existing)
                    for existing in list_rel.findall(f"{{{TEI_NS}}}relation")
                }
            if signature not in signatures[list_rel]:
                list_rel.append(deepcopy(rel))
                signatures[list_rel].add(signature)
                appended += 1

    for kind, (filename, _, _) in INDICES.items():
        doc = documents[kind]
        ET.indent(doc, space="  ")
        doc.write(
            str(output_overrides.get(filename, indices_dir / filename)),
            encoding="UTF-8",
            xml_declaration=True,
            pretty_print=True,
        )
    return appended


def enrich_index(relations_file, index_file, output_file):
    """Compatibility entry point: enrich all sibling indices, redirecting one output."""
    index_path = Path(index_file)
    if index_path.name not in {filename for filename, _, _ in INDICES.values()}:
        raise ValueError(f"Unknown index filename: {index_path.name}")
    output_path = Path(output_file).resolve()
    for filename, _, _ in INDICES.values():
        if filename != index_path.name and output_path == (index_path.parent / filename).resolve():
            raise ValueError(f"Output would overwrite another index: {output_file}")
    return enrich_indices(relations_file, index_path.parent, {index_path.name: output_file})


def parse_args():
    parser = argparse.ArgumentParser(
        description="Enrich all TEI indices with relations and directly related PMB entities"
    )
    parser.add_argument("-r", "--relations", required=True, help="PMB relations XML file")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("-d", "--indices-dir", help="Directory containing the five TEI indices")
    group.add_argument("-i", "--index", help="One index; all sibling indices are also enriched")
    parser.add_argument("-o", "--output", help="Output for --index (other indices are updated in place)")
    args = parser.parse_args()
    if args.output and not args.index:
        parser.error("--output requires --index")
    return args


def main():
    args = parse_args()
    if args.index:
        enrich_index(args.relations, args.index, args.output or args.index)
    else:
        enrich_indices(args.relations, args.indices_dir)


if __name__ == "__main__":
    main()