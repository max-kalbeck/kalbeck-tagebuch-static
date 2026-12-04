<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet 
    xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:local="http://dse-static.foo.bar"
    version="2.0" exclude-result-prefixes="xsl tei xs local">
    <xsl:output encoding="UTF-8" media-type="text/html" method="html" version="5.0" indent="yes" omit-xml-declaration="yes"/>
    
    <xsl:import href="partials/html_navbar.xsl"/>
    <xsl:import href="partials/html_head.xsl"/>
    <xsl:import href="partials/html_footer.xsl"/>
    <xsl:import href="partials/datatables_import.xsl"/>
    <xsl:import href="partials/blockquote.xsl"/>
    <xsl:import href="partials/zotero.xsl"/>

    <xsl:template name="mentioned-entity-count">
        <xsl:param name="types" as="xs:string+"/>
        <xsl:variable name="refs" select="distinct-values(
            for $ref in .//tei:body//tei:rs[@type = $types]/@ref
            return tokenize(normalize-space($ref), '\s+'))"/>
        <xsl:value-of select="count($refs[starts-with(., '#')])"/>
    </xsl:template>

    <xsl:template match="/">
        <xsl:variable name="doc_title" select="'Inhaltsverzeichnis'"/>
        <xsl:variable name="link" select="'toc.html'"/>
        <html class="h-100" lang="{$default_lang}">
            <head>
                <xsl:call-template name="html_head">
                    <xsl:with-param name="html_title" select="$doc_title"></xsl:with-param>
                </xsl:call-template>
                <xsl:call-template name="zoterMetaTags">
                    <xsl:with-param name="pageId" select="$link"></xsl:with-param>
                    <xsl:with-param name="zoteroTitle" select="$doc_title"></xsl:with-param>
                </xsl:call-template>
                <xsl:call-template name="datatables_import" />
            </head>
            
            <body class="d-flex flex-column h-100">
            <xsl:call-template name="nav_bar"/>
                <main class="flex-shrink-0 flex-grow-1">
                    <nav style="--bs-breadcrumb-divider: '>';" aria-label="breadcrumb" class="ps-5 p-3">
                        <ol class="breadcrumb">
                            <li class="breadcrumb-item">
                                <a href="index.html">
                                    <xsl:value-of select="$project_short_title"/>
                                </a>
                            </li>
                            <li class="breadcrumb-item active" aria-current="page">
                                <xsl:value-of select="$doc_title"/>
                            </li>
                        </ol>
                    </nav>
                    <div class="container">
                        <h1><xsl:value-of select="$doc_title"/></h1>
                        <table data-dt-order-column="Dateiname" data-dt-order-dir="asc" id="myTable"  class="table table-striped">
                            <thead>
                                <tr>
                                    <!-- CHANGE: adopt from krp-static -->
                                    <th scope="col" data-dt-searchlist="true" data-dt-search="false" data-dt-column-search="true">Titel</th>
                                    <th scope="col" data-dt-visible="false" data-dt-search="false">titel_</th>
                                    <th scope="col" data-dt-searchlist="false" data-dt-search="false">Dateiname</th>
                                    <th scope="col" data-dt-visible="false" data-dt-order="disable">ID</th>
                                    <th scope="col">ISO-Datum</th>
                                    <th scope="col" data-dt-visible="false" data-dt-colvis="true" data-dt-searchlist="true">Tag</th>
                                    <th scope="col" data-dt-visible="false" data-dt-colvis="true" data-dt-searchlist="true">Monat</th>
                                    <th scope="col">Erwähnte Personen</th>
                                    <th scope="col" data-dt-visible="false" data-dt-colvis="true">Erwähnte Orte</th>
                                    <th scope="col" data-dt-visible="false" data-dt-colvis="true">Erwähnte Institutionen</th>
                                    <th scope="col" data-dt-visible="false" data-dt-colvis="true">Erwähnte Ereignisse</th>
                                </tr>
                            </thead>
                            <tbody>
                                <xsl:for-each
                                    select="collection('../data/editions?select=*.xml')//tei:TEI">
                                    <xsl:sort select="@xml:id" />
                                    <xsl:variable name="full_path">
                                        <xsl:value-of select="@xml:id"/>
                                    </xsl:variable>
                                    <xsl:variable name="iso-date" select="string((.//tei:titleStmt/tei:title[@type='iso-date']/@when-iso)[1])"/>
                                    <xsl:variable name="date" select="if ($iso-date castable as xs:date) then xs:date($iso-date) else ()"/>
                                    <tr>
                                         <td>
                                            <a>
                                                <xsl:attribute name="href">
                                                  <xsl:value-of
                                                  select="replace($full_path, '.xml', '.html')"
                                                  />
                                                </xsl:attribute>
                                                <xsl:value-of
                                                    select=".//tei:titleStmt/tei:title[@level='a']/text()"/>
                                            </a>
                                        </td>
                                         <td>
                                            <xsl:value-of select=".//tei:titleStmt/tei:title[2]/text()"/>
                                        </td>
                                       
                                        <td>
                                            <xsl:value-of select="tokenize($full_path, '/')[last()]"
                                            />
                                        </td>
                                         <td>
                                            <xsl:value-of select="replace(tokenize($full_path, '/')[last()], '.xml', '')"/>
                                        </td>
                                        <td><xsl:value-of select="$iso-date"/></td>
                                        <td><xsl:if test="exists($date)"><xsl:value-of select="('Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag')[xs:integer((($date - xs:date('1900-01-01')) div xs:dayTimeDuration('P1D') mod 7 + 7) mod 7) + 1]"/></xsl:if></td>
                                        <td><xsl:if test="exists($date)"><xsl:value-of select="('Jänner', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember')[month-from-date($date)]"/></xsl:if></td>
                                        <td><xsl:call-template name="mentioned-entity-count"><xsl:with-param name="types" select="'person'"/></xsl:call-template></td>
                                        <td><xsl:call-template name="mentioned-entity-count"><xsl:with-param name="types" select="'place'"/></xsl:call-template></td>
                                        <td><xsl:call-template name="mentioned-entity-count"><xsl:with-param name="types" select="('org', 'institution')"/></xsl:call-template></td>
                                        <td><xsl:call-template name="mentioned-entity-count"><xsl:with-param name="types" select="'event'"/></xsl:call-template></td>
                                    </tr>
                                </xsl:for-each>
                            </tbody>
                        </table>
                        <div id="custom-info-box" class="small text-muted mt-2" />
                        <div class="text-center p-4">
                            <xsl:call-template name="blockquote">
                                <xsl:with-param name="pageId" select="'toc.html'"/>
                            </xsl:call-template>
                        </div>
                    </div>
                </main>
                <xsl:call-template name="html_footer"/>
                <xsl:call-template name="datatables_import" />
                <script src="js/datatables_custom/datatables_custom.js"/>
            </body>
        </html>
    </xsl:template>
</xsl:stylesheet>