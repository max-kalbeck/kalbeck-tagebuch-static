<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:local="urn:entities" version="3.0" exclude-result-prefixes="xsl tei xs map local">

    <xsl:variable name="relation-labels" as="map(*)" select="
    map {
        'arbeitet-fur': 'arbeitet für',
        'arbeitet-in': 'arbeitet in',
        'arbeitet-zusammen-mit': 'arbeitet zusammen mit',
        'beerdigt-in': 'beerdigt in',
        'bekommt-zugeschrieben': 'bekommt zugeschrieben',
        'besitzt': 'besitzt',
        'deportiert-nach': 'deportiert nach',
        'geboren-in': 'geboren in',
        'gestorben-in': 'gestorben in',
        'halt-sich-auf-in': 'hält sich auf in',
        'hat-anonym-veroffentlicht': 'hat anonym veröffentlicht',
        'hat-bearbeitet': 'hat bearbeitet',
        'hat-ein-vorwortnachwort-verfasst-zu': 'hat ein Vorwort/Nachwort verfasst zu',
        'hat-einen-beitrag-geschaffen-zu': 'hat einen Beitrag geschaffen zu',
        'hat-geschaffen': 'hat geschaffen',
        'hat-geschaffen-textgrundlage-von': 'hat geschaffen (Textgrundlage) von',
        'hat-geschaffen-vertonung': 'hat geschaffen (Vertonung)',
        'hat-herausgegeben': 'hat herausgegeben',
        'hat-illustriert': 'hat illustriert',
        'hat-ubersetzt': 'hat übersetzt',
        'hat-unter-einem-kurzel-veroffentlicht': 'hat unter einem Kürzel veröffentlicht',
        'hat-unter-pseudonym-geschrieben': 'hat unter Pseudonym geschrieben',
        'in-beruflichem-bezug-zu': 'in beruflichem Bezug zu',
        'in-bezug-zu': 'in Bezug zu',
        'in-intimer-beziehung-zu': 'in intimer Beziehung zu',
        'ist-befreundet-mit': 'ist befreundet mit',
        'ist-biologisches-elternteil-von': 'ist biologisches Elternteil von',
        'ist-cousincousine-von': 'ist Cousin/Cousine von',
        'ist-eigentumereigentumerin-von': 'ist Eigentümer/Eigentümerin von',
        'ist-elternteil-von': 'ist Elternteil von',
        'ist-geschwister-von': 'ist Geschwister von',
        'ist-groelternteil-von': 'ist Großelternteil von',
        'ist-groonkelgrotante-von': 'ist Großonkel/Großtante von',
        'ist-halbgeschwister-von': 'ist Halbgeschwister von',
        'ist-lehrerlehrerin-von': 'ist Lehrer/Lehrerin von',
        'ist-mitglied-bei': 'ist Mitglied bei',
        'ist-onkeltante-von': 'ist Onkel/Tante von',
        'ist-patepatin-von': 'ist Pate/Patin von',
        'ist-stiefelternteil-von': 'ist Stiefelternteil von',
        'ist-verheiratet-mit': 'ist verheiratet mit',
        'ist-verheiratet-mit-scheidung': 'ist verheiratet mit (Scheidung)',
        'ist-verheiratet-mit-verwitwet': 'ist verheiratet mit (verwitwet)',
        'ist-verschwagert-mit': 'ist verschwägert mit',
        'leitet': 'leitet',
        'lernenderlernende-an': 'Lernender/Lernende an',
        'mitwirkend': 'mitwirkend',
        'moglicherweise-biologischer-elternteil-von': 'möglicherweise biologischer Elternteil von',
        'steht-in-bezug-zu': 'steht in Bezug zu',
        'teilnehmend': 'teilnehmend',
        'unterstutzt': 'unterstützt',
        'wird-erwahnt-in': 'wird erwähnt in',
        'wird-hauptsachlich-behandelt-in': 'wird hauptsächlich behandelt in',
        'wohnhaft-in': 'wohnhaft in'
    }
"/>

    <xsl:variable name="inverse-relation-labels" as="map(*)" select="
    map {
        'arbeitet-fur': 'ist Arbeitgeber von',
        'arbeitet-in': 'ist Arbeitsort von',
        'arbeitet-zusammen-mit': 'arbeitet zusammen mit',
        'beerdigt-in': 'ist Begräbnisort von',
        'bekommt-zugeschrieben': 'ist zugeschrieben an',
        'besitzt': 'ist im Besitz von',
        'deportiert-nach': 'ist Deportationsort von',
        'geboren-in': 'ist Geburtsort von',
        'gestorben-in': 'ist Sterbeort von',
        'halt-sich-auf-in': 'ist Aufenthaltsort von',
        'hat-anonym-veroffentlicht': 'wurde anonym veröffentlicht von',
        'hat-bearbeitet': 'wurde bearbeitet von',
        'hat-ein-vorwortnachwort-verfasst-zu': 'hat ein Vorwort/Nachwort von',
        'hat-einen-beitrag-geschaffen-zu': 'enthält einen Beitrag von',
        'hat-geschaffen': 'wurde geschaffen von',
        'hat-geschaffen-textgrundlage-von': 'hat eine Textgrundlage von',
        'hat-geschaffen-vertonung': 'wurde vertont von',
        'hat-herausgegeben': 'wurde herausgegeben von',
        'hat-illustriert': 'wurde illustriert von',
        'hat-ubersetzt': 'wurde übersetzt von',
        'hat-unter-einem-kurzel-veroffentlicht': 'wurde unter einem Kürzel veröffentlicht von',
        'hat-unter-pseudonym-geschrieben': 'wurde unter Pseudonym geschrieben von',
        'in-beruflichem-bezug-zu': 'in beruflichem Bezug zu',
        'in-bezug-zu': 'in Bezug zu',
        'in-intimer-beziehung-zu': 'in intimer Beziehung zu',
        'ist-befreundet-mit': 'ist befreundet mit',
        'ist-biologisches-elternteil-von': 'ist biologisches Kind von',
        'ist-cousincousine-von': 'ist Cousin/Cousine von',
        'ist-eigentumereigentumerin-von': 'ist Eigentum von',
        'ist-elternteil-von': 'ist Kind von',
        'ist-geschwister-von': 'ist Geschwister von',
        'ist-groelternteil-von': 'ist Enkelkind von',
        'ist-groonkelgrotante-von': 'ist Großneffe/Großnichte von',
        'ist-halbgeschwister-von': 'ist Halbgeschwister von',
        'ist-lehrerlehrerin-von': 'ist Schüler/Schülerin von',
        'ist-mitglied-bei': 'hat als Mitglied',
        'ist-onkeltante-von': 'ist Neffe/Nichte von',
        'ist-patepatin-von': 'ist Patenkind von',
        'ist-stiefelternteil-von': 'ist Stiefkind von',
        'ist-verheiratet-mit': 'ist verheiratet mit',
        'ist-verheiratet-mit-scheidung': 'ist verheiratet mit (Scheidung)',
        'ist-verheiratet-mit-verwitwet': 'ist verheiratet mit (verwitwet)',
        'ist-verschwagert-mit': 'ist verschwägert mit',
        'leitet': 'wird geleitet von',
        'lernenderlernende-an': 'hat als Lernenden/Lernende',
        'mitwirkend': 'hat als mitwirkende Person',
        'moglicherweise-biologischer-elternteil-von': 'ist möglicherweise biologisches Kind von',
        'steht-in-bezug-zu': 'steht in Bezug zu',
        'teilnehmend': 'hat als teilnehmende Person',
        'unterstutzt': 'wird unterstützt von',
        'wird-erwahnt-in': 'erwähnt',
        'wird-hauptsachlich-behandelt-in': 'behandelt hauptsächlich',
        'wohnhaft-in': 'ist Wohnort von'
    }
"/>

    <xsl:variable name="local-entity-ids" as="map(xs:string, xs:boolean)" select="map:merge(for $id in collection(resolve-uri('../../data/indices?select=list*.xml', static-base-uri()))//@xml:id return map:entry(string($id), true()))"/>

    <!-- entities without an own page in the indices link to the PMB instead of a non-existent local page -->
    <xsl:function name="local:entity-href" as="xs:string">
        <xsl:param name="key" as="xs:string"/>
        <xsl:sequence select="if (map:contains($local-entity-ids, $key)) then concat($key, '.html')
            else concat('https://pmb.acdh.oeaw.ac.at/entity/', replace($key, '^pmb', ''), '/')"/>
    </xsl:function>

    <!-- computes the 'authority:ID' display label for an idno; @subtype names the source register
         so mirrored pmb links from different sister projects aren't all shown under the same 'pmb:' label -->
    <xsl:function name="local:idno-label" as="xs:string">
        <xsl:param name="idno" as="element(tei:idno)"/>
        <xsl:variable name="value" select="string($idno)"/>
        <xsl:variable name="subtype" select="string($idno/@subtype)"/>
        <xsl:choose>
            <xsl:when test="not(starts-with($value, 'http'))">
                <xsl:sequence select="$value"/>
            </xsl:when>
            <xsl:when test="matches($value, 'd-nb.info/gnd/')">
                <xsl:sequence select="concat('gnd:', replace($value, '^.*gnd/([^/]+)$', '$1'))"/>
            </xsl:when>
            <!-- <xsl:when test="matches($value, 'doi.org/')">
                <xsl:sequence select="concat('doi:', replace($value, '^.*?(10\.\d{4,9}/.*)$', '$1'))"/>
            </xsl:when> -->
            <xsl:when test="matches($value, 'wikidata\.org/(entity|wiki)/Q\d+')">
                <xsl:sequence select="concat('wikidata:', replace($value, '^.*/(Q\d+).*$', '$1'))"/>
            </xsl:when>
            <xsl:when test="matches($value, 'geonames\.org/\d+')">
                <xsl:sequence select="concat('geonames:', replace($value, '^.*geonames\.org/(\d+).*$', '$1'))"/>
            </xsl:when>
            <xsl:when test="$subtype = 'pmb' and matches($value, 'pmb.acdh.oeaw.ac.at')">
                <xsl:sequence select="concat('pmb:', replace($value, '^.*/(\d+)(?:\.html)?/?$', '$1'))"/>
            </xsl:when>
            <xsl:when test="$subtype != '' and map:contains($shorthands, $subtype)">
                <xsl:sequence select="$shorthands($subtype)"/>
            </xsl:when>
            <xsl:when test="$subtype != ''">
                <xsl:sequence select="$subtype"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:sequence select="$value"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

    <xsl:variable name="shorthands" as="map(xs:string, xs:string)">
        <xsl:map>
            <xsl:map-entry key="'ansorge'" select="'Conrad Ansorge'"/>
            <xsl:map-entry key="'auden-musulin-papers'" select="'Auden Musilin Papers'"/>
            <xsl:map-entry key="'bahr-textverzeichnis'" select="'Hermann Bahr: Textverzeichnis'"/>
            <xsl:map-entry key="'bahr-tsn'" select="'Hermann Bahr: Tagebücher, Skizzenbücher, Notizhefte'"/>
            <xsl:map-entry key="'brahms-online'" select="'Brahms-online'"/>
            <xsl:map-entry key="'brenner'" select="'Der Brenner'"/>
            <xsl:map-entry key="'dla-marbach'" select="'Deutsches Literaturarchiv: Marbach'"/>
            <xsl:map-entry key="'fackel'" select="'Die Fackel'"/>
            <xsl:map-entry key="'hanslick-online'" select="'Hanslick Online'"/>
            <xsl:map-entry key="'legalkraus'" select="'Karl Kraus: Rechtsakten der Kanzlei Oskar Samek'"/>
            <xsl:map-entry key="'oebl'" select="'Österreichisches Bibliographisches Lexikon'"/>
            <xsl:map-entry key="'oeml'" select="'Österreichisches Musiklexikon'"/>
            <xsl:map-entry key="'schnitzler-bahr'" select="'Hermann Bahr – Arthur Schnitzler: Briefwechsel, Aufzeichnungen, Dokumente'"/>
            <xsl:map-entry key="'schnitzler-briefe'" select="'Arthur Schnitzler: Briefwechsel mit Autorinnen und Autoren'"/>
            <xsl:map-entry key="'schnitzler-interviews'" select="'Arthur Schnitzler: Interviews, Meinungen, Proteste'"/>
            <xsl:map-entry key="'schnitzler-kultur'" select="'Arthur Schnitzler: Kulturveranstaltungen'"/>
            <xsl:map-entry key="'schnitzler-tagebuch'" select="'Arthur Schnitzler: Tagebuch'"/>
            <xsl:map-entry key="'schoenberg-ue'" select="'The Correspondence between Arnold Schönberg and his Publishers Universal-Edition and Verlag Dreililien'"/>
            <xsl:map-entry key="'schubert-digital'" select="'Schubert-digital'"/>
            <xsl:map-entry key="'semantickraus'" select="'SemanticKraus'"/>
            <xsl:map-entry key="'wedekind-korrespondenz'" select="'Frank Wedekinds Korrespondenz digital'"/>
            <xsl:map-entry key="'wienerschnitzler'" select="'Wiener Schnitzler'"/>
            <xsl:map-entry key="'wiengeschichtewiki'" select="'Wien Geschichte Wiki'"/>
            <xsl:map-entry key="'wikipedia'" select="'Wikipedia'"/>
            <xsl:map-entry key="'zweig-digital'" select="'Stefan Zweig Digital'"/>
        </xsl:map>
    </xsl:variable>

    <!-- friendly attribution names for hosts that serve person portraits; unmapped hosts
         fall back to showing the raw hostname -->
    <xsl:variable name="image-sources" as="map(xs:string, xs:string)">
        <xsl:map>
            <xsl:map-entry key="'upload.wikimedia.org'" select="'Wikipedia'"/>
            <xsl:map-entry key="'commons.wikimedia.org'" select="'Wikipedia'"/>
            <xsl:map-entry key="'digital.onb.ac.at'" select="'Österreichische Nationalbibliothek'"/>
            <xsl:map-entry key="'iiif.onb.ac.at'" select="'Österreichische Nationalbibliothek'"/>
            <xsl:map-entry key="'images.metmuseum.org'" select="'The Metropolitan Museum of Art'"/>
        </xsl:map>
    </xsl:variable>

    <xsl:variable name="month-names" as="map(xs:string, xs:string)">
        <xsl:map>
            <xsl:map-entry key="'01'" select="'Jänner'"/>
            <xsl:map-entry key="'02'" select="'Februar'"/>
            <xsl:map-entry key="'03'" select="'März'"/>
            <xsl:map-entry key="'04'" select="'April'"/>
            <xsl:map-entry key="'05'" select="'Mai'"/>
            <xsl:map-entry key="'06'" select="'Juni'"/>
            <xsl:map-entry key="'07'" select="'Juli'"/>
            <xsl:map-entry key="'08'" select="'August'"/>
            <xsl:map-entry key="'09'" select="'September'"/>
            <xsl:map-entry key="'10'" select="'Oktober'"/>
            <xsl:map-entry key="'11'" select="'November'"/>
            <xsl:map-entry key="'12'" select="'Dezember'"/>
        </xsl:map>
    </xsl:variable>

    <!-- turns an ISO "yyyy-mm-dd" date into "d. Monatsname yyyy"; anything else (years only,
         "vor 1935", "Juni 1942", etc.) is passed through unchanged -->
    <xsl:function name="local:format-date" as="xs:string">
        <xsl:param name="date" as="xs:string"/>
        <xsl:choose>
            <xsl:when test="matches($date, '^\d{4}-\d{2}-\d{2}$')">
                <xsl:variable name="year" select="substring($date, 1, 4)"/>
                <xsl:variable name="month" select="substring($date, 6, 2)"/>
                <xsl:variable name="day" select="substring($date, 9, 2)"/>
                <xsl:sequence select="concat(xs:integer($day), '. ', $month-names($month), ' ', $year)"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:sequence select="$date"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

    <!-- subtypes of authority/norm-data registries; everything else linked via @subtype
         is a sister project reference and gets listed under "Projekte" instead -->
    <xsl:variable name="authority-subtypes" select="('pmb', 'gnd', 'wikidata', 'geonames')"/>
    <xsl:variable name="wiki-subtypes" select="('wiengeschichtewiki', 'wikipedia')"/>

    <!-- ===================================================================
         Generic helper: renders a list of <dd> items
           - 0 items : nothing
           - 1 item  : plain <dt>Label</dt><dd>…</dd>
           - 2+ items: collapsible <details> with <summary>Label</summary> and a nested <dl>
         $items is the already-built sequence of <dd> elements,
         $count the number of source nodes they were built from.
         =================================================================== -->
    <xsl:template name="collapsible-list">
        <xsl:param name="summary" as="xs:string"/>
        <xsl:param name="count" as="xs:integer"/>
        <xsl:param name="items" as="node()*"/>
        <xsl:choose>
            <xsl:when test="$count gt 3">
                <details type="collapsible">
                    <summary>
                        <xsl:value-of select="$summary"/>
                    </summary>
                    <dl>
                        <xsl:sequence select="$items"/>
                    </dl>
                </details>
            </xsl:when>
            <xsl:when test="$count ge 1">
                <dt>
                    <xsl:value-of select="$summary"/>
                </dt>
                <dl>
                    <xsl:sequence select="$items"/>
                </dl>
            </xsl:when>
        </xsl:choose>
    </xsl:template>

    <!-- renders one group of idnos (authorities / projects / wikis) as a <dd class="…"> per entry -->
    <xsl:template name="render-idno-group">
        <xsl:param name="summary" as="xs:string"/>
        <xsl:param name="idnos" as="element(tei:idno)*"/>
        <xsl:param name="class" as="xs:string"/>
        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="$summary"/>
            <xsl:with-param name="count" select="count($idnos)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="$idnos">
                    <xsl:sort select="local:idno-label(.)"/>
                    <xsl:variable name="label" select="local:idno-label(.)"/>
                    <dd class="{$class}">
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="$label"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="$label"/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="render-idno-list">
        <xsl:variable name="authorities" select="./tei:idno[@subtype = $authority-subtypes]"/>
        <xsl:variable name="wikis" select="./tei:idno[@subtype = $wiki-subtypes]"/>
        <xsl:variable name="projects" select="./tei:idno[not(@subtype = $authority-subtypes) and not(@subtype = $wiki-subtypes)]"/>

        <xsl:call-template name="render-idno-group">
            <xsl:with-param name="summary" select="'Normdaten'"/>
            <xsl:with-param name="idnos" select="$authorities"/>
            <xsl:with-param name="class" select="'authority-entry'"/>
        </xsl:call-template>
        <xsl:call-template name="render-idno-group">
            <xsl:with-param name="summary" select="'Projekte'"/>
            <xsl:with-param name="idnos" select="$projects"/>
            <xsl:with-param name="class" select="'project-entry'"/>
        </xsl:call-template>
        <xsl:call-template name="render-idno-group">
            <xsl:with-param name="summary" select="'Wikis'"/>
            <xsl:with-param name="idnos" select="$wikis"/>
            <xsl:with-param name="class" select="'wiki-entry'"/>
        </xsl:call-template>
    </xsl:template>

    <!-- "Erwähnt in" list, shared by all entity types -->
    <xsl:template name="render-mentions">
        <xsl:variable name="mentions" select="./tei:noteGrp/tei:note[@type = 'mentions']"/>
        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Erwähnt in'"/>
            <xsl:with-param name="count" select="count($mentions)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="$mentions">
                    <dd>
                        <a href="{replace(@target, '.xml', '.html')}">
                            <xsl:value-of select="./text()"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="render-relations">
        <xsl:variable name="person-id" select="replace(@xml:id, '^pmb', '')"/>
        <xsl:variable name="relations" select="./tei:listRelation/tei:relation[not(@name = ('geboren-in', 'gestorben-in'))]"/>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Beziehungen'"/>
            <xsl:with-param name="count" select="count($relations)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="$relations">

                    <xsl:variable name="active" select="replace(@active, '^#', '')"/>
                    <xsl:variable name="passive" select="replace(@passive, '^#', '')"/>

                    <xsl:variable name="is-active" select="$active = $person-id"/>

                    <xsl:variable name="other-id" select="if ($is-active) then $passive else $active"/>

                    <!-- Determine the entity type of the other endpoint -->
                    <xsl:variable name="relation-other-type" select="
                        if (@type = 'personperson') then 'person'
                        else if ($is-active) then substring-after(@type, 'person')
                        else substring-before(@type, 'person')
                    "/>
                    <xsl:variable name="other-type" select="
                        if ($relation-other-type = 'work') then 'bibl'
                        else if ($relation-other-type = 'institution') then 'org'
                        else $relation-other-type
                    "/>

                    <!-- Select the corresponding index -->
                    <xsl:variable name="other-index" as="document-node()?">
                        <xsl:if test="$other-type = ('person', 'bibl', 'event', 'org', 'place')">
                            <xsl:sequence select="
                            doc(resolve-uri(
                                concat('../../data/indices/list', $other-type, '.xml'),
                                static-base-uri()
                            ))
                        "/>
                        </xsl:if>
                    </xsl:variable>

                    <!-- Retrieve the entity -->
                    <xsl:variable name="other-entity" select="$other-index//*[@xml:id = concat('pmb', $other-id)]"/>

                    <!-- Extract its display name -->
                    <xsl:variable name="other-name">
                        <xsl:choose>
                            <xsl:when test="$other-type = 'person'">
                                <xsl:value-of select="normalize-space(string-join($other-entity/tei:persName[1]//text(), ' '))"/>
                            </xsl:when>
                            <xsl:when test="$other-type = 'bibl'">
                                <xsl:value-of select="normalize-space(string-join($other-entity/tei:title[1]//text(), ' '))"/>
                            </xsl:when>
                            <xsl:when test="$other-type = 'event'">
                                <xsl:value-of select="normalize-space(string-join($other-entity/tei:eventName[1]//text(), ' '))"/>
                            </xsl:when>
                            <xsl:when test="$other-type = 'org'">
                                <xsl:value-of select="normalize-space(string-join($other-entity/tei:orgName[1]//text(), ' '))"/>
                            </xsl:when>
                            <xsl:when test="$other-type = 'place'">
                                <xsl:value-of select="normalize-space(string-join($other-entity/tei:placeName[1]//text(), ' '))"/>
                            </xsl:when>
                        </xsl:choose>
                    </xsl:variable>
                    <xsl:variable name="relation-name" select="
        if ($is-active) then
            (map:get($relation-labels, string(@name)), string(@name))[1]
        else
            (map:get($inverse-relation-labels, string(@name)), string(@name))[1]
    "/>

                    <dd>
                        <xsl:value-of select="$relation-name"/>
                        <xsl:text> </xsl:text>
                        <a href="pmb{$other-id}.html">
                            <xsl:value-of select="if (normalize-space($other-name) != '') then $other-name else $other-id"/>
                        </a>
                    </dd>

                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>
    </xsl:template>

    <xsl:template match="tei:bibl" name="bibl_detail">
        <dl>
            <xsl:call-template name="collapsible-list">
                <xsl:with-param name="summary" select="'Autor*innen'"/>
                <xsl:with-param name="count" select="count(./tei:author)"/>
                <xsl:with-param name="items" as="node()*">
                    <xsl:for-each select="./tei:author">
                        <dd>
                            <xsl:choose>
                                <xsl:when test="@key">
                                    <a href="{local:entity-href(@key)}">
                                        <xsl:value-of select="string-join(.//text())"/>
                                    </a>
                                </xsl:when>
                                <xsl:otherwise>
                                    <xsl:value-of select="string-join(.//text())"/>
                                </xsl:otherwise>
                            </xsl:choose>
                        </dd>
                    </xsl:for-each>
                </xsl:with-param>
            </xsl:call-template>
            <xsl:if test="./tei:date">
                <dt>Datum</dt>
                <dd>
                    <xsl:value-of select="./tei:date"/>
                </dd>
            </xsl:if>
            <xsl:call-template name="render-idno-list"/>
            <xsl:call-template name="render-mentions"/>
        </dl>
    </xsl:template>

    <xsl:template match="tei:org" name="org_detail">
        <dl>
            <xsl:call-template name="collapsible-list">
                <xsl:with-param name="summary" select="'Name'"/>
                <xsl:with-param name="count" select="count(./tei:orgName)"/>
                <xsl:with-param name="items" as="node()*">
                    <xsl:for-each select="./tei:orgName">
                        <dd>
                            <xsl:value-of select="."/>
                        </dd>
                    </xsl:for-each>
                </xsl:with-param>
            </xsl:call-template>
            <xsl:if test="./tei:desc">
                <dt>Beschreibung</dt>
                <dd>
                    <xsl:value-of select="./tei:desc[@type = 'entity_type']"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:note">
                <dt>Notiz</dt>
                <dd>
                    <xsl:value-of select="./tei:note"/>
                </dd>
            </xsl:if>
            <xsl:call-template name="render-idno-list"/>
            <xsl:call-template name="render-mentions"/>
        </dl>
    </xsl:template>

    <xsl:template match="tei:person" name="person_detail">
        <!-- "modal" (default): single column with the portrait centred above the info list,
             used for entity-mention popups within an edition page.
             "page": two columns with the portrait on the right, used on the person's own page. -->
        <xsl:param name="layout" select="'modal'"/>
        <xsl:variable name="person-xml-id" select="string(@xml:id)"/>
        <xsl:variable name="person-index" select="doc(resolve-uri(concat('../../data/indices/list', local-name(), '.xml'), static-base-uri()))"/>
        <xsl:variable name="person-name" select="normalize-space(string-join(./tei:persName[1]//text(), ' '))"/>
        <xsl:variable name="person-image" select="string((
            ./tei:figure/tei:graphic/@url,
            root(.)//tei:person[@xml:id = $person-xml-id]/tei:figure/tei:graphic/@url,
            $person-index//tei:person[@xml:id = $person-xml-id]/tei:figure/tei:graphic/@url
        )[1])"/>
        <xsl:variable name="person-wikipedia-link" select="string((
            ./tei:idno[@subtype = 'wikipedia'],
            root(.)//tei:person[@xml:id = $person-xml-id]/tei:idno[@subtype = 'wikipedia'],
            $person-index//tei:person[@xml:id = $person-xml-id]/tei:idno[@subtype = 'wikipedia']
        )[1])"/>
        <xsl:variable name="image-host" select="replace($person-image, '^https?://([^/]+)/.*$', '$1')"/>
        <xsl:variable name="image-source-name" select="if (map:contains($image-sources, $image-host)) then $image-sources($image-host) else $image-host"/>
        <xsl:variable name="image-link" select="if ($person-wikipedia-link != '' and matches($image-host, 'wikimedia')) then $person-wikipedia-link else $person-image"/>

        <xsl:variable name="portrait">
            <figure class="figure portrait">
                <img src="{$person-image}" alt="{$person-name}" class="img-fluid"/>
                <figcaption class="figure-caption">
                    <xsl:value-of select="concat($person-name, '. Bild von ')"/><a href="{$image-link}">
                    <xsl:value-of select="$image-source-name"/>
                </a> übernommen.</figcaption>
        </figure>
    </xsl:variable>

    <xsl:variable name="info">
        <xsl:variable name="birth-date" select="local:format-date(string(./tei:birth/tei:date))"/>
        <xsl:variable name="birth-place" select="string((./tei:birth/tei:settlement/tei:placeName[@type = 'pref'])[1])"/>
        <xsl:variable name="birth-place-url" select="string((./tei:birth/tei:settlement/@key)[1])"/>
        <xsl:variable name="death-date" select="local:format-date(string(./tei:death/tei:date))"/>
        <xsl:variable name="death-place" select="string((./tei:death/tei:settlement/tei:placeName[@type = 'pref'])[1])"/>
        <xsl:variable name="death-place-url" select="string((./tei:death/tei:settlement/@key)[1])"/>

        <xsl:variable name="birth">
            <xsl:choose>
                <xsl:when test="$birth-date != '' and $birth-place != ''">
                    <xsl:value-of select="concat($birth-date, ', ', $birth-place)"/>
                </xsl:when>
                <xsl:when test="$birth-date != ''">
                    <xsl:value-of select="$birth-date"/>
                </xsl:when>
                <xsl:when test="$birth-place != ''">
                    <a href="{ $birth-place-url }">
                        <xsl:value-of select="$birth-place"/>
                    </a>
                </xsl:when>
            </xsl:choose>
        </xsl:variable>

        <xsl:variable name="death">
            <xsl:choose>
                <xsl:when test="$death-date != '' and $death-place != ''">
                    <xsl:value-of select="concat($death-date, ', ', $death-place)"/>
                </xsl:when>
                <xsl:when test="$death-date != ''">
                    <xsl:value-of select="$death-date"/>
                </xsl:when>
                <xsl:when test="$death-place != ''">
                    <a href="{ $death-place-url }">
                        <xsl:value-of select="$death-place"/>
                    </a>
                </xsl:when>
            </xsl:choose>
        </xsl:variable>

        <xsl:if test="$birth-date != '' or $birth-place != ''">
            <dt>Geboren</dt>
            <dd>
                <xsl:if test="$birth-date != ''">
                    <xsl:value-of select="$birth-date"/>
                </xsl:if>
                <xsl:if test="$birth-date != '' and $birth-place != ''">, </xsl:if>
                <xsl:if test="$birth-place != ''">
                    <a href="pmb{$birth-place-url}.html">
                        <xsl:value-of select="$birth-place"/>
                    </a>
                </xsl:if>
            </dd>
        </xsl:if>

         <xsl:if test="$death-date != '' or $death-place != ''">
            <dt>Gestorben</dt>
            <dd>
                <xsl:if test="$death-date != ''">
                    <xsl:value-of select="$death-date"/>
                </xsl:if>
                <xsl:if test="$death-date != '' and $death-place != ''">, </xsl:if>
                <xsl:if test="$death-place != ''">
                    <a href="pmb{$death-place-url}.html">
                        <xsl:value-of select="$death-place"/>
                    </a>
                </xsl:if>
            </dd>
        </xsl:if>
        <xsl:call-template name="render-idno-list"/>
        <xsl:call-template name="render-mentions"/>
        <xsl:call-template name="render-relations"/>
    </xsl:variable>

    <xsl:choose>
        <xsl:when test="$layout = 'page'">
            <div class="row">
                <div class="{if ($person-image != '') then 'col-md-8' else 'col-12'}">
                    <dl>
                        <xsl:sequence select="$info"/>
                    </dl>
                </div>
                <xsl:if test="$person-image != ''">
                    <div class="col-md-4">
                        <xsl:sequence select="$portrait"/>
                    </div>
                </xsl:if>
            </div>
        </xsl:when>
        <xsl:otherwise>
            <dl>
                <xsl:if test="$person-image != ''">
                    <div class="text-center mb-3">
                        <xsl:sequence select="$portrait"/>
                    </div>
                </xsl:if>
                <xsl:sequence select="$info"/>
            </dl>
        </xsl:otherwise>
    </xsl:choose>
</xsl:template>

<xsl:template match="tei:event" name="event_detail">
    <dl>
        <xsl:if test="./@when-iso">
            <dt>Datum</dt>
            <dd>
                <xsl:value-of select="./@when-iso"/>
            </dd>
        </xsl:if>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Bezeichnung'"/>
            <xsl:with-param name="count" select="count(./tei:eventName)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="./tei:eventName">
                    <dd>
                        <xsl:value-of select="normalize-space(string-join(.//text()))"/>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Veranstaltet von'"/>
            <xsl:with-param name="count" select="count(./tei:note[@type = 'listorg']/tei:listOrg/tei:org)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="./tei:note[@type = 'listorg']/tei:listOrg/tei:org">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="./tei:orgName/@key">
                                <a href="{local:entity-href(./tei:orgName[1]/@key)}">
                                    <xsl:value-of select="normalize-space(string-join(./tei:orgName[1]//text()))"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="normalize-space(string-join(./tei:orgName[1]//text()))"/>
                            </xsl:otherwise>
                        </xsl:choose>
                        <xsl:if test="@role">
                            <xsl:text> (</xsl:text>
                            <xsl:value-of select="@role"/>
                            <xsl:text>)</xsl:text>
                        </xsl:if>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Ort'"/>
            <xsl:with-param name="count" select="count(./tei:listPlace/tei:place)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="./tei:listPlace/tei:place">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="./tei:placeName/@key">
                                <a href="{local:entity-href(./tei:placeName[1]/@key)}">
                                    <xsl:value-of select="normalize-space(string-join(./tei:placeName[1]//text()))"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="normalize-space(string-join(./tei:placeName[1]//text()))"/>
                            </xsl:otherwise>
                        </xsl:choose>
                        <xsl:if test="./tei:placeName/@role">
                            <xsl:text> (</xsl:text>
                            <xsl:value-of select="./tei:placeName[1]/@role"/>
                            <xsl:text>)</xsl:text>
                        </xsl:if>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Beteiligte'"/>
            <xsl:with-param name="count" select="count(./tei:listPerson/tei:person)"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="./tei:listPerson/tei:person">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="./tei:persName/@key">
                                <a href="{local:entity-href(./tei:persName[1]/@key)}">
                                    <xsl:value-of select="normalize-space(string-join(./tei:persName[1]//text()))"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="normalize-space(string-join(./tei:persName[1]//text()))"/>
                            </xsl:otherwise>
                        </xsl:choose>
                        <xsl:if test="@role">
                            <xsl:text> (</xsl:text>
                            <xsl:value-of select="@role"/>
                            <xsl:text>)</xsl:text>
                        </xsl:if>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Werke'"/>
            <xsl:with-param name="count" select="count(./tei:listBibl/tei:bibl[not(@type = 'collections')])"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="./tei:listBibl/tei:bibl[not(@type = 'collections')]">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="./tei:title/@key">
                                <a href="{local:entity-href(./tei:title[1]/@key)}">
                                    <xsl:value-of select="normalize-space(string-join(./tei:title[1]//text()))"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="normalize-space(string-join(./tei:title[1]//text()))"/>
                            </xsl:otherwise>
                        </xsl:choose>
                        <xsl:if test="./tei:note[@type = 'relation-type']">
                            <xsl:text> (</xsl:text>
                            <xsl:value-of select="./tei:note[@type = 'relation-type'][1]"/>
                            <xsl:text>)</xsl:text>
                        </xsl:if>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>

        <xsl:call-template name="render-idno-list"/>
        <xsl:call-template name="render-mentions"/>
    </dl>
</xsl:template>

<xsl:template match="tei:place" name="place_detail">
    <dl>
        <dt>Ortsname</dt>
        <dd>
            <xsl:choose>
                <xsl:when test="./tei:settlement/tei:placeName">
                    <xsl:value-of select="./tei:settlement/tei:placeName[1]"/>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:value-of select="./tei:placeName[1]"/>
                </xsl:otherwise>
            </xsl:choose>
        </dd>

        <xsl:call-template name="collapsible-list">
            <xsl:with-param name="summary" select="'Teil von'"/>
            <xsl:with-param name="count" select="count(./tei:location[@type = 'located_in_place'])"/>
            <xsl:with-param name="items" as="node()*">
                <xsl:for-each select="./tei:location[@type = 'located_in_place']">
                    <dd>
                        <a href="{local:entity-href(./tei:placeName[1]/@key)}">
                            <xsl:value-of select="./tei:placeName[1]"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:with-param>
        </xsl:call-template>

        <xsl:if test="./tei:country">
            <dt>Land</dt>
            <dd>
                <xsl:value-of select="./tei:country"/>
            </dd>
        </xsl:if>
        <xsl:if test="./tei:settlement">
            <dt>Ortstyp</dt>
            <dd>
                <xsl:value-of select="./tei:settlement/@type"/>
,                <xsl:value-of select="./tei:desc[@type = 'entity_type']"/>
            </dd>
        </xsl:if>
        <xsl:call-template name="render-idno-list"/>
        <xsl:if test=".//tei:location">
            <dt>Breitengrad</dt>
            <dd>
                <xsl:value-of select="tokenize(./tei:location[1]/tei:geo[1], '\s')[1]"/>
            </dd>
        </xsl:if>
        <xsl:if test=".//tei:location">
            <dt>Längengrad</dt>
            <dd>
                <xsl:value-of select="tokenize(./tei:location[1]/tei:geo[1], '\s')[2]"/>
            </dd>
        </xsl:if>
        <xsl:call-template name="render-mentions"/>
    </dl>
</xsl:template>
</xsl:stylesheet>
