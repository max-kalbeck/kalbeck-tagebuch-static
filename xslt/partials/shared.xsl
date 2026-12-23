<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    exclude-result-prefixes="xs tei"
    version="2.0">
    
    <xsl:import href="entities.xsl"/>

    <xsl:template match="tei:div">
        <div><xsl:apply-templates/></div>
    </xsl:template>
    <xsl:template match="tei:div[matches(@type, '^level[0-9]+$')]">
        <div class="{@type}">
            <xsl:apply-templates/>
        </div>
    </xsl:template>
    <xsl:template match="tei:div[@type='section']">
        <div class="section">
            <xsl:apply-templates/>
        </div>
    </xsl:template>


    <xsl:template match="tei:head[parent::tei:div[matches(@type, '^level[0-9]+$')]]">
        <xsl:variable name="level" select="replace(parent::tei:div/@type, '^level', '')"/>
        <xsl:element name="{concat('h', $level)}">
            <xsl:if test="@xml:id">
                <xsl:attribute name="id" select="@xml:id"/>
            </xsl:if>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:head[parent::tei:div[@type='section']]">
        <h2>
            <xsl:if test="@xml:id">
                <xsl:attribute name="id" select="@xml:id"/>
            </xsl:if>
            <xsl:apply-templates/>
        </h2>
    </xsl:template>
    <xsl:template match="tei:pb">
        <span class="anchor-pb" id="{concat('pb-', count(preceding::tei:pb) + 1)}"></span>
        <span class="{normalize-space(concat('pb ', @type))}" source="{if(@corresp) then @corresp else @facs}"><xsl:value-of select="./@n"/></span>
    </xsl:template>

    <xsl:template match="tei:unclear">
        <abbr title="unleserlich"  class="editorial-note" data-bs-toggle="modal" data-bs-target="#unclear-modal"><xsl:apply-templates/></abbr>
    </xsl:template>


    <xsl:template match="tei:del">
            <strike><xsl:apply-templates/></strike>
    </xsl:template>
    <xsl:template match="tei:cit">
        <cite><xsl:apply-templates/></cite>
    </xsl:template>
    <xsl:template match="tei:quote">
        <blockquote><xsl:apply-templates/></blockquote>
    </xsl:template>
    <xsl:template match="tei:date">
        <span class="date"><xsl:apply-templates/></span>
    </xsl:template>
    <xsl:template match="tei:seg">
        <span><xsl:apply-templates/></span>
    </xsl:template>
    <xsl:template match="tei:lb">
        <br/>
    </xsl:template>
     <xsl:template match="tei:code">
        <code><xsl:apply-templates/></code>
    </xsl:template>

    <xsl:template match="tei:note">
        <xsl:element name="a">
            <xsl:attribute name="name">
                <xsl:text>fna_</xsl:text>
                <xsl:number level="any" format="1" count="tei:note"/>
            </xsl:attribute>
            <xsl:attribute name="href">
                <xsl:text>#fn</xsl:text>
                <xsl:number level="any" format="1" count="tei:note"/>
            </xsl:attribute>
            <xsl:attribute name="title">
                <xsl:value-of select="normalize-space(.)"/>
            </xsl:attribute>
            <sup>
                <xsl:number level="any" format="1" count="tei:note"/>
            </sup>
        </xsl:element>
    </xsl:template>

    <xsl:template match="tei:list[not(@type)][ancestor::tei:body] | tei:list[@type='unordered']">
        <xsl:choose>
            <xsl:when test="ancestor::tei:body">
                <ul>
                    <xsl:apply-templates/>
                </ul>
            </xsl:when>
        </xsl:choose>
    </xsl:template>
    <xsl:template match="tei:item">
        <xsl:choose>
            <xsl:when test="parent::tei:list[@type='unordered']|ancestor::tei:body">
                <li><xsl:apply-templates/></li>
            </xsl:when>
        </xsl:choose>
    </xsl:template>

   <!-- <xsl:template match="tei:*[@rendition]">
        <xsl:element name="{local-name()}">
            <xsl:attribute name="class"
                select="string-join(tokenize(normalize-space(@rendition), '\s+') ! replace(., '^#', ''), ' ')"/>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template> -->

   <xsl:template match="tei:*[@rendition]" priority="10">
    <xsl:variable name="classes"
        select="tokenize(normalize-space(@rendition), '\s+') ! replace(., '^#', '')"/>

    <xsl:variable name="result">
        <xsl:next-match/>
    </xsl:variable>

    <xsl:apply-templates select="$result/node()" mode="add-rendition">
        <xsl:with-param name="classes" select="$classes"/>
    </xsl:apply-templates>
</xsl:template>

<xsl:template match="*" mode="add-rendition">
    <xsl:param name="classes"/>

    <xsl:copy>
        <xsl:if test="@class or exists($classes)">
            <xsl:attribute name="class"
                select="string-join(distinct-values((
                    for $class in tokenize(normalize-space(@class), '\s+')[. != '']
                    return if (starts-with($class, '#') and substring($class, 2) = $classes)
                           then substring($class, 2) else $class,
                    $classes[. != '']
                )), ' ')"/>
        </xsl:if>
        <xsl:copy-of select="@* except @class"/>
        <xsl:apply-templates select="node()" mode="copy-output"/>
    </xsl:copy>
</xsl:template>

<xsl:template match="@* | node()" mode="copy-output">
    <xsl:copy>
        <xsl:apply-templates select="@* | node()" mode="copy-output"/>
    </xsl:copy>
</xsl:template>

<xsl:template match="text() | comment() | processing-instruction()" mode="add-rendition">
    <xsl:copy/>
</xsl:template>

  <xsl:template match="tei:floatingText">
        <span class="float-text">
            <xsl:apply-templates/>
        </span>
    </xsl:template>

    <xsl:template match="tei:ref">
        <a class="ref {@type}" href="{@target}"><xsl:apply-templates/></a>
    </xsl:template>
    <xsl:template match="tei:lg">
        <p><xsl:apply-templates/></p>
    </xsl:template>
    <xsl:template match="tei:l">
        <xsl:apply-templates/><br/>
    </xsl:template>

   <xsl:template match="tei:p">
    <p id="{concat('p-', count(preceding::tei:p) + 1)}">
        <xsl:if test="@rendition">
            <xsl:attribute name="class">
                <xsl:value-of select="@rendition"/>
            </xsl:attribute>
        </xsl:if>
        <xsl:apply-templates/>
    </p>
</xsl:template>

    <xsl:template match="tei:c">
        <span class="char">
            <xsl:apply-templates/>
        </span>
    </xsl:template>

    <xsl:template match="tei:hi">
    <span class="{@rendition}">
        <xsl:apply-templates/>
    </span>
</xsl:template>
    
    <xsl:template match="tei:table">
        <xsl:element name="table">
            <xsl:attribute name="class">
                <xsl:text>table table-bordered table-striped table-condensed table-hover</xsl:text>
            </xsl:attribute>
            <xsl:element name="tbody">
                <xsl:apply-templates/>
            </xsl:element>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:row">
        <xsl:element name="tr">
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:cell">
        <xsl:element name="td">
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    <xsl:template match="tei:rs">
        <xsl:variable name="entity-class">
            <xsl:choose>
                <xsl:when test="@type = 'person'">persons</xsl:when>
                <xsl:when test="@type = 'place'">places</xsl:when>
                <xsl:when test="@type = ('work', 'bibl')">works</xsl:when>
                <xsl:when test="@type = ('org', 'institution')">orgs</xsl:when>
                <xsl:when test="@type = 'event'">events</xsl:when>
            </xsl:choose>
        </xsl:variable>
        <xsl:variable name="entity-refs" select="tokenize(normalize-space(@ref), '\s+')"/>
        <xsl:variable name="multi-ref-id" select="concat('multi-', generate-id())"/>
        <xsl:variable name="nested-ref-id" select="concat('nested-', generate-id())"/>

        <xsl:choose>
            <!-- embedded rs: rendered as text only, the enclosing rs below provides the combined trigger/modal -->
            <xsl:when test="ancestor::tei:rs">
                <xsl:apply-templates/>
            </xsl:when>
            <!-- rs wrapping one or more nested rs: combine the whole chain into a single trigger/modal -->
            <xsl:when test="descendant::tei:rs">
                <xsl:variable name="nested-classes" select="
                    distinct-values(
                        for $n in (self::tei:rs | descendant::tei:rs)
                        return
                            if ($n/@type = 'person') then 'persons'
                            else if ($n/@type = 'place') then 'places'
                            else if ($n/@type = ('work', 'bibl')) then 'works'
                            else if ($n/@type = ('org', 'institution')) then 'orgs'
                            else if ($n/@type = 'event') then 'events'
                            else ()
                    )"/>
                <span class="{string-join($nested-classes, ' ')} entity" data-bs-toggle="modal" data-bs-target="#{$nested-ref-id}">
                    <xsl:apply-templates/>
                </span>
            </xsl:when>
            <xsl:when test="$entity-class != '' and count($entity-refs) > 1">
                <span class="{$entity-class} entity" data-bs-toggle="modal" data-bs-target="#{$multi-ref-id}">
                    <xsl:if test="$entity-class = 'orgs' and @xml:id">
                        <xsl:attribute name="id">
                            <xsl:value-of select="@xml:id"/>
                        </xsl:attribute>
                    </xsl:if>
                    <xsl:apply-templates/>
                </span>
            </xsl:when>
            <xsl:when test="$entity-class != ''">
                <span class="{$entity-class} entity" data-bs-toggle="modal" data-bs-target="{$entity-refs[1]}">
                    <xsl:apply-templates/>
                </span>
            </xsl:when>
            <xsl:otherwise>
                <xsl:apply-templates/>
            </xsl:otherwise>
        </xsl:choose>
        <xsl:if test="following-sibling::node()[1][self::tei:rs]">
            <xsl:text> </xsl:text>
        </xsl:if>
    </xsl:template>

    <xsl:template match="tei:rs[@type = ('person', 'place', 'work', 'bibl', 'org', 'institution', 'event')][count(tokenize(normalize-space(@ref), '\s+')) > 1]" mode="multi-ref-modal">
        <xsl:variable name="context-rs" select="."/>
        <xsl:variable name="entity-refs" select="tokenize(normalize-space(@ref), '\s+')"/>
        <xsl:variable name="multi-ref-id" select="concat('multi-', generate-id())"/>
        <xsl:variable name="label" select="normalize-space(string-join(.//text()))"/>

        <div class="modal fade" id="{$multi-ref-id}" data-bs-keyboard="true" tabindex="-1" aria-label="{$label}" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h1 class="modal-title fs-5"><xsl:value-of select="$label"/></h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Schließen"/>
                    </div>
                    <div class="modal-body">
                        <xsl:for-each select="$entity-refs">
                            <xsl:variable name="entity-ref" select="."/>
                            <xsl:variable name="entity-node" select="root($context-rs)//tei:*[@xml:id = substring-after($entity-ref, '#')][1]"/>
                            <xsl:if test="$entity-node">
                                <xsl:for-each select="$entity-node">
                                    <xsl:call-template name="render-entity-section"/>
                                </xsl:for-each>
                            </xsl:if>
                            <xsl:if test="$entity-node and position() != last()">
                                <hr/>
                            </xsl:if>
                        </xsl:for-each>
                    </div>
                </div>
            </div>
        </div>
    </xsl:template>

    <!-- rs chains produced by nested tei:rs (e.g. an event containing the org/institution that constitutes it):
         gather every rs in the chain, outer to inner, and render one modal listing all of their entities in that order. -->
    <xsl:template match="tei:rs[descendant::tei:rs][not(ancestor::tei:rs)]" mode="nested-ref-modal">
        <xsl:variable name="context-rs" select="."/>
        <xsl:variable name="chain" select="self::tei:rs | descendant::tei:rs"/>
        <xsl:variable name="nested-ref-id" select="concat('nested-', generate-id())"/>
        <xsl:variable name="label" select="normalize-space(string-join(.//text()))"/>
        <xsl:variable name="entity-nodes" select="
            for $r in $chain return
                for $ref in tokenize(normalize-space($r/@ref), '\s+') return
                    root($context-rs)//tei:*[@xml:id = substring-after($ref, '#')][1]"/>

        <div class="modal fade" id="{$nested-ref-id}" data-bs-keyboard="true" tabindex="-1" aria-label="{$label}" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h1 class="modal-title fs-5"><xsl:value-of select="$label"/></h1>
                         <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Schließen"/>
                    </div>
                    <div class="modal-body">
                        <xsl:for-each select="$entity-nodes">
                            <xsl:call-template name="render-entity-section"/>
                            <xsl:if test="position() != last()">
                                <hr/>
                            </xsl:if>
                        </xsl:for-each>
                    </div>
                </div>
            </div>
        </div>
    </xsl:template>

    <xsl:template name="render-entity-title">
        <xsl:choose>
            <xsl:when test="self::tei:person">
                <xsl:value-of select="normalize-space(string-join(./tei:persName[1]//text(), ' '))"/>
            </xsl:when>
            <xsl:when test="self::tei:place">
                <xsl:value-of select="normalize-space(string-join(./tei:placeName[1]//text()))"/>
            </xsl:when>
            <xsl:when test="self::tei:org">
                <xsl:value-of select="normalize-space(string-join(./tei:orgName[1]//text()))"/>
            </xsl:when>
            <xsl:when test="self::tei:bibl">
                <xsl:value-of select="normalize-space(string-join(./tei:title[1]//text()))"/>
            </xsl:when>
            <xsl:when test="self::tei:event">
                <xsl:value-of select="normalize-space(string((./tei:eventName[1], @n, @xml:id)[1]))"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="string(@xml:id)"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="render-entity-detail">
        <xsl:choose>
            <xsl:when test="self::tei:person">
                <xsl:call-template name="person_detail"/>
            </xsl:when>
            <xsl:when test="self::tei:place">
                <xsl:call-template name="place_detail"/>
            </xsl:when>
            <xsl:when test="self::tei:org">
                <xsl:call-template name="org_detail"/>
            </xsl:when>
            <xsl:when test="self::tei:bibl">
                <xsl:call-template name="bibl_detail"/>
            </xsl:when>
            <xsl:when test="self::tei:event">
                <xsl:call-template name="event_detail"/>
            </xsl:when>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="render-entity-section">
        <div class="mb-4">
            <h2 class="fs-6"><a href="{@xml:id}.html"><xsl:call-template name="render-entity-title"/></a></h2>
            <xsl:call-template name="render-entity-detail"/>
        </div>
    </xsl:template>

    <xsl:template name="render-entity-modal">
        <xsl:variable name="selfLink">
            <xsl:value-of select="concat(data(@xml:id), '.html')"/>
        </xsl:variable>
        <xsl:variable name="name">
            <xsl:call-template name="render-entity-title"/>
        </xsl:variable>

        <div class="modal fade" id="{@xml:id}" data-bs-keyboard="true" tabindex="-1" aria-label="{normalize-space($name)}" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header">
                        <h1 class="modal-title fs-5"><a href="{$selfLink}"><xsl:value-of select="normalize-space($name)"/></a></h1>
                         <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Schließen"/>
                    </div>
                    <div class="modal-body">
                        <xsl:call-template name="render-entity-detail"/>
                    </div>
                </div>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:listPerson">
        <xsl:apply-templates/>
    </xsl:template>

    <xsl:template match="tei:person | tei:place | tei:org | tei:bibl | tei:event[@xml:id]">
        <xsl:call-template name="render-entity-modal"/>
    </xsl:template>

    <xsl:template match="tei:listPlace">
        <xsl:apply-templates/>
    </xsl:template>
    
    <xsl:template match="tei:listOrg">
        <xsl:apply-templates/>
    </xsl:template>

    <xsl:template match="tei:listBibl">
        <xsl:apply-templates/>
    </xsl:template>

    <xsl:template match="tei:listEvent">
        <xsl:apply-templates select="tei:event[@xml:id]"/>
    </xsl:template>
</xsl:stylesheet>
