#!/bin/bash
#uv run pyscripts/purge_relations.py -r data/extern/relations.xml -o data/extern/relations.xml  data/editions/*xml
uv run pyscripts/enrich_index.py -r data/extern/relations.xml -d data/indices
