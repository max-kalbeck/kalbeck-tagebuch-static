<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet 
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0" xmlns:xs="http://www.w3.org/2001/XMLSchema"
    version="2.0" exclude-result-prefixes="xsl tei xs">
    <xsl:output encoding="UTF-8" media-type="text/html" method="html" version="5.0" indent="yes" omit-xml-declaration="yes"/>
    
    <xsl:import href="partials/html_navbar.xsl"/>
    <xsl:import href="partials/html_head.xsl"/>
    <xsl:import href="partials/html_footer.xsl"/>
    <xsl:import href="partials/datatables_import.xsl"/>
    <xsl:import href="partials/entities.xsl"/>
    <xsl:import href="partials/blockquote.xsl"/>
    <xsl:import href="partials/zotero.xsl"/>

    <xsl:template match="/">
        <xsl:variable name="doc_title" select="'Ereignisregister'"/>
        <!-- It gets  the title wrong upstream
        
        <xsl:variable name="doc_title"
            select="normalize-space(string((.//tei:titleStmt/tei:title[@level='a'], .//tei:titleStmt/tei:title[@type='main'], .//tei:titleStmt/tei:title)[1]))"/>
            -->
        <xsl:variable name="link" select="'listevent.html'"/>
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
                        <h1>
                            <xsl:value-of select="$doc_title"/>
                        </h1>

                        <table id="myTable" data-dt-order-column="Ereignis" data-dt-order-dir="asc" class="table table-striped">
                            <thead>
                                <tr>
                                    <th scope="col" data-dt-visible="false">#</th>
                                    <th scope="col" data-dt-searchlist="true" data-dt-column-search="true">Ereignis</th>
                                    <th scope="col" data-dt-searchlist="false">Datum</th>
                                    <th scope="col" data-dt-searchlist="true">Ort</th>
                                    <th scope="col" data-dt-searchlist="false" data-dt-sort-button="true">Erwähnungen</th>
                                    <th scope="col" data-dt-searchlist="false" data-dt-order="disable"  data-dt-order-status="false">ID</th>
                                </tr>
                            </thead>
                            <tbody>
                                <xsl:for-each select=".//tei:event[@xml:id][not(tokenize(normalize-space(@ana), '\s+') = '#relation-only')]">
                                    <xsl:sort select="@when-iso" order="descending"/>
                                    <xsl:sort select="normalize-space(string-join(./tei:eventName[1]//text()))"/>
                                    <xsl:variable name="id" select="data(@xml:id)"/>
                                    <xsl:variable name="name" select="normalize-space(string-join(./tei:eventName[1]//text()))"/>
                                    <xsl:variable name="place" select="normalize-space(string-join(./tei:listPlace/tei:place[1]/tei:placeName[1]//text()))"/>
                                    <tr>
                                        <td>
                                            <a href="{concat($id, '.html')}">
                                                <i class="bi bi-link-45deg"/>
                                            </a>
                                        </td>
                                        <td>
                                            <a href="{concat($id, '.html')}">
                                                <xsl:value-of select="$name"/>
                                            </a>
                                        </td>
                                        <td>
                                            <xsl:value-of select="@when-iso"/>
                                        </td>
                                        <td>
                                            <xsl:value-of select="$place"/>
                                        </td>
                                        <td>
                                            <xsl:value-of select="count(.//tei:note[@type='mentions'])"/>
                                        </td>
                                        <td>
                                            <xsl:value-of select="$id"/>
                                        </td>
                                    </tr>
                                </xsl:for-each>
                            </tbody>
                        </table>
                        <div id="custom-info-box" class="small text-muted mt-2" />
                        <div class="text-center p-4">
                            <xsl:call-template name="blockquote">
                                <xsl:with-param name="pageId" select="'listevent.html'"/>
                            </xsl:call-template>
                        </div>
                    </div>
                </main>
                <xsl:call-template name="html_footer"/>
                <script src="js/datatables_custom/datatables_custom.js"/>
            </body>
        </html>


        <xsl:for-each select=".//tei:event[@xml:id]">
            <xsl:sort select="@when-iso" order="descending"/>
            <xsl:sort select="normalize-space(string-join(./tei:eventName[1]//text()))"/>
            <xsl:variable name="filename" select="concat(./@xml:id, '.html')"/>
            <xsl:variable name="name" select="normalize-space(string-join(./tei:eventName[1]//text()))"></xsl:variable>
            <xsl:result-document href="{$filename}">
                <html class="h-100" lang="{$default_lang}">
                    <head>
                        <xsl:call-template name="html_head">
                            <xsl:with-param name="html_title" select="$name"></xsl:with-param>
                        </xsl:call-template>
                        <xsl:call-template name="zoterMetaTags">
                            <xsl:with-param name="pageId" select="$filename"></xsl:with-param>
                            <xsl:with-param name="zoteroTitle" select="$name"></xsl:with-param>
                        </xsl:call-template>
                    </head>

                    <body class="d-flex flex-column h-100">
                        <xsl:call-template name="nav_bar"/>
                        <main class="flex-shrink-0 flex-grow-1">
                            <nav style="--bs-breadcrumb-divider: '>';" aria-label="breadcrumb" class="ps-5 p-3">
                                <ol class="breadcrumb">
                                    <li class="breadcrumb-item">
                                        <a href="index.html"><xsl:value-of select="$project_short_title"/></a>
                                    </li>
                                    <li class="breadcrumb-item">
                                        <a href="listevent.html"><xsl:value-of select="$doc_title"/></a>
                                    </li>
                                </ol>
                            </nav>
                            <div class="container">
                                <h1>
                                    <xsl:value-of select="$name"/>
                                </h1>
                                <xsl:call-template name="event_detail"/>
                                <div class="text-center p-4">
                                    <xsl:call-template name="blockquote">
                                        <xsl:with-param name="currentTitle" select="$name"/>
                                        <xsl:with-param name="pageId" select="$filename"/>
                                    </xsl:call-template>
                                </div> 
                            </div>
                        </main>
                        <xsl:call-template name="html_footer"/>
                    </body>
                </html>
            </xsl:result-document>
        </xsl:for-each>
    </xsl:template>
</xsl:stylesheet>