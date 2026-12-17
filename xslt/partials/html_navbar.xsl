<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="#all" version="2.0">
    <xsl:template name="nav_bar">
        <header>
            <nav aria-label="Primary" class="navbar navbar-expand-lg bg-body-tertiary">
                <div class="container-fluid">
                    <a class="navbar-brand" href="index.html">
                        <img src="images/logo_networking_practices_1900_white.svg" alt="{$project_short_title}"/>
                    </a>
                    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarSupportedContent" aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">
                        <span class="navbar-toggler-icon"></span>
                    </button>
                    <div class="collapse navbar-collapse" id="navbarSupportedContent">
                        <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                            <li class="nav-item dropdown">
                                 <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">Das Projekt</a>
                                <ul class="dropdown-menu">
                                    <li>
                                        <a title="Praktiken des Netzwerkens in Wien um 1900" class="dropdown-item" href="about.html">Praktiken des Netzwerkens in Wien um 1900</a>
                                    </li>
                                     <li>
                                        <a title="Publikationen" class="dropdown-item disabled" href="publications.html">Publikationen</a>
                                    </li>
                                     <li>
                                        <a title="Team" class="dropdown-item disabled" href="team.xml">Team</a>
                                    </li>
                                    <li>
                                        <a title="Bibliografie" class="dropdown-item disabled" href="bibliography.xml">Bibliografie</a>
                                    </li>
                                </ul>
                            </li>                              
                            <li class="nav-item">
                                <a class="nav-link" href="toc.html">Editionseinheiten</a>
                            </li>
                             <li class="nav-item">
                                <a class="nav-link" href="calendar.html">Kalender</a>
                            </li>
                            <li class="nav-item dropdown">
                                <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">Register</a>
                                <ul class="dropdown-menu">
                                    <li>
                                        <a class="dropdown-item" href="listperson.html">Personen</a>
                                    </li>
                                    <li>
                                        <a class="dropdown-item" href="listplace.html">Orte</a>
                                    </li>
                                    <li>
                                        <a class="dropdown-item" href="listorg.html">Organisationen</a>
                                    </li>
                                    <li>
                                        <a class="dropdown-item" href="listbibl.html">Werke</a>
                                    </li>
                                     <li>
                                        <a class="dropdown-item" href="listevent.html">Ereignisse</a>
                                    </li>
                                </ul>
                               
                            </li>
                            <li class="nav-item dropdown">
                                 <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">Technisches</a>
                                <ul class="dropdown-menu">
                                     <li>
                                        <a title="Kodierungsrichtlinien" class="dropdown-item" href="encoding.html">Kodierungsrichtlinien</a>
                                    </li>
                                    <li>
                                        <a title="API" class="dropdown-item" href="api.xml">API</a>
                                    </li>
                                </ul>
                            </li>
                        </ul>
                        <form class="d-flex" role="search" method="GET" action="search.html">
                            <input class="form-control me-2" type="search" placeholder="Suche" aria-label="Suche" name="kalbeck-tagebuch-static[query]"></input>
                            <button class="btn btn-primary" type="submit">Suche</button>
                        </form>
                    </div>
                </div>
            </nav>
        </header>
    </xsl:template>
</xsl:stylesheet>