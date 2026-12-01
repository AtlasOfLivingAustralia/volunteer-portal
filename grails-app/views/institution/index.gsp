<%@ page import="au.org.ala.volunteer.ProjectActiveFilterType; au.org.ala.volunteer.ProjectStatusFilterType" contentType="text/html;charset=UTF-8" %>
<html xmlns="http://www.w3.org/1999/html">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><cl:pageTitle title="${institutionInstance.name ?: 'unknown'}" /></title>
    <content tag="primaryColour">${institutionInstance.themeColour}</content>
    <content tag="pageType">institution</content>
    <script type="text/javascript" src="https://www.google.com/jsapi"></script>

    <asset:stylesheet src="digivol-image-resize.css"/>
    <asset:script>

        $(document).ready(function () {
            const BASE_URL = "${createLink(controller: 'institution', action: 'index', id: institutionInstance.id)}";
            const PAGE_PARAMS = ['mode', 'q', 'statusFilter', 'activeFilter'];

            $("#searchForm").on('submit', function (e) {
                e.preventDefault();
                bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
            });

            $('#searchbox').keypress(function (e) {
                if (e.which === 13) {
                    e.preventDefault();
                    bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
                }
            });
        });

    </asset:script>

</head>

<body class="content ${institutionInstance.themeColour}">
<cl:headerContent title="${institutionInstance.name}" selectedNavItem="institutions" hideTitle="${true}" complexBodyMarkup="1">
    <%pageScope.crumbs = [[link: createLink(controller: 'institution', action: 'list'), label: message(code: 'default.institutions.label', default: 'Institutions')]] %>
    <div class="row">
        <div class="d-block d-lg-none order-xs-first text-center mb-3">
            <img src="<cl:institutionLogoUrl id="${institutionInstance.id}"/>" class="img-fluid institution-logo-main" alt="${institutionInstance.name}">
        </div>
        <div class="col-lg-4 order-xs-last order-lg-first">
            <img src="<cl:institutionLogoUrl id="${institutionInstance.id}"/>" class="d-none d-lg-block img-fluid institution-logo-main mb-3" alt="${institutionInstance.name}">

            <div class="card shadow-sm mt-5">
                <div class="card-body">
                    <ul class="list-group list-group-flush">
                        <g:if test="${institutionInstance?.displayContact}">
                        <li class="list-group-item">
                            <span class="fw-semibold">Email address</span>
                            <span class="small d-block ps-2 pt-2"><a href="mailto:${institutionInstance.contactEmail}">${institutionInstance.contactName}</a></span>
                        </li>
                        <li class="list-group-item">
                            <span class="fw-semibold">Phone</span>
                            <span class="small d-block ps-2 pt-2">${institutionInstance.contactPhone}</span>
                        </li>
                        </g:if>
                        <li class="list-group-item">
                            <span class="fw-semibold">Website</span>
                            <span class="small d-block ps-2 pt-2">
                                <a target="_blank"
                                   href="${(institutionInstance.websiteUrl?.startsWith("http")) ? "" : "http://"}${institutionInstance.websiteUrl}" target="_blank">${(institutionInstance.websiteUrl?.startsWith("http")) ? institutionInstance.websiteUrl?.substring(7) : institutionInstance.websiteUrl}</a>
                            </span>
                        </li>
                    </ul>
                </div>
            </div>
        </div>
        <div class="col-lg-8 order-lg-last">
            <h1 class="">${institutionInstance.name}</h1>
            <g:if test="${institutionInstance.isInactive}">
                <h2><small><web:badge badge="inactive"><g:message code="status.inactive" /></web:badge></small></h2>
            </g:if>
            <p style="margin-top: 20px;"><%=institutionInstance.description%></p>
            <div class="cta-primary ">
                <a class="btn btn-primary" href="#expeditionList" role="button">See our expeditions
                    <span class="fa fa-arrow-down"></span></a>

                <cl:ifAdmin>
                    <g:link style="margin-right: 5px;" class="btn btn-sm btn-outline-secondary"
                            controller="institutionAdmin" action="edit" id="${institutionInstance.id}"><i class="fa fa-cog"></i>&nbsp;Settings</g:link>&nbsp;
                    <g:link style="margin-right: 5px;" class="btn btn-sm btn-outline-secondary"
                            controller="admin" action="manageUserRoles" params="${[institution: institutionInstance?.id]}"><i class="fa fa-user"></i>&nbsp;User Permissions</g:link>&nbsp;
                </cl:ifAdmin>
            </div>
        </div>
    </div>
    <div class="progress-summary ">
        <div class="container">
            <div class="row">
                <div class="col-12">
                    <div class="expedition-progress">
                        <g:set var="tv" value="${(taskCounts?.percentTranscribed as Integer) - (taskCounts?.percentValidated as Integer)}"/>
                        <div class="progress">
                            <div class="progress-bar progress-bar-success" style="width: ${taskCounts?.percentValidated}%">
                                <span class="visually-hidden">${taskCounts?.percentValidated}% Complete</span>
                            </div>
                            <div class="progress-bar progress-bar-transcribed" style="width: ${tv}%">
                                <span class="visually-hidden">${tv}% Complete</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-5 g-3 project-stat-cards">
                <div class="col">
                    <div class="card project-stat-card h-100 text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${underwayProjects}</div>
                            <div class="project-stat-label">Underway Expeditions</div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card project-stat-card h-100 text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${completedProjects}</div>
                            <div class="project-stat-label">Completed Expeditions</div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card project-stat-card h-100 text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${taskCounts?.percentTranscribed ?: 0}%</div>
                            <div class="project-stat-label">Transcribed</div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card project-stat-card h-100 text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${taskCounts?.percentValidated ?: 0}%</div>
                            <div class="project-stat-label">Validated</div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card project-stat-card h-100 text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${taskCounts?.taskCount ?: 0}</div>
                            <div class="project-stat-label">Tasks</div>
                        </div>
                    </div>
                </div>
                <div id="expeditionList"></div>
            </div>
        </div>
    </div>

</cl:headerContent>

<section id="main-content">
    <div class="container">
        <div class="row">
            <div class="col-12 col-lg-12 col-xl-8">
                <div class="row">
                    <div class="card-filter row">
                        <!-- Search Bar -->
                        <div class="col-md-9">
                            <div class="input-group float-start">
                                <span class="input-group-text bg-white border-end-0 text-muted"><i class="fa fa-search"></i></span>
                                <label class="visually-hidden" for="searchbox">Search Expeditions</label>
                                <input type="text" class="form-control border-start-0 ps-0" placeholder="Search Expeditions..." id="searchbox">
                            </div>
                        </div>

%{--                        <div class="btn-group float-end" role="group" aria-label="...">--}%
%{--                            <a href="?mode=" class="btn btn-outline-secondary btn-sm ${params.mode != 'list' ? 'active' : ''}"><i class="fa fa-th-large"></i></a>--}%
%{--                            <a href="?mode=list" class="btn btn-outline-secondary btn-sm ${params.mode == 'list' ? 'active' : ''}"><i class="fa fa-th-list"></i></a>--}%
%{--                        </div>--}%

                        <div class="col-md-3 pt-sm-2">
                            <div class="btn-group float-end" role="group" style="margin-right: -1rem;" aria-label="Grid/List View">
                                <a href="${createLink(action: 'index', params: queryStringParams + [mode: 'grid'])}"
                                   class="btn btn-outline-secondary btn-sm ${params.mode != 'grid' ? '' : 'active'}">
                                    <i class="fa fa-th-large "></i>
                                </a>
                                <a href="${createLink(action:'index', params: queryStringParams)}"
                                   class="btn btn-outline-secondary btn-sm ${params.mode == 'grid' ? '' : 'active'}">
                                    <i class="fa fa-th-list"></i>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <div class="align-items-baseline">
                        <p class="float-start mb-1 text-muted fw-medium">
                            <g:if test="${params.q || params.tag}">
                                Expeditions matching:
                                <g:if test="${params.q}">
                                    <web:badge id="searchKeywordBadge" badge="keyword" class="ms-2" aria-label="Search Keyword">
                                        <i class="fa fa-times-circle pointer delete-search-keyword me-1" title="Remove Search Keyword Filter"></i><span id="searchKeywordBadgeText">${params.q}</span>
                                    </web:badge>
                                </g:if>
                                <g:if test="${params.tag}">
                                    <web:badge id="tagKeywordBadge" badge="project" class="ms-2" aria-label="Tag Keyword">
                                        <i class="fa fa-times-circle pointer delete-tag-keyword me-1" title="Remove Tag Keyword Filter"></i><span id="tagKeywordBadgeText">${params.tag}</span>
                                    </web:badge>
                                </g:if>
                            </g:if>
                            <g:else>
                                All Expeditions
                            </g:else>
                            <br />
                            <web:badge class="small bg-secondary mt-2">Showing <g:formatNumber number="${filteredProjectsCount}" type="number"/> expeditions</web:badge>
                        </p>

                        <g:set var="statusFilterMode" value="${ params.statusFilter ?: ProjectStatusFilterType.showAll}" />
                        <g:set var="activeFilterMode" value="${ params.activeFilter ?: ProjectActiveFilterType.showAll}" />
                        <g:set var="urlParams" value="${[sort: params.sort ?: "", order: params.order ?: "", offset: 0, q: params.q ?: "", mode: params.mode ?: "", statusFilter:statusFilterMode, activeFilter: activeFilterMode]}" />

                        <div class="btn-group float-end d-none" aria-label="Filter by status" style="padding-right: 10px">
                            <g:each in="${ProjectStatusFilterType.values()}" var="mode">
                                <g:set var="href" value="?${(urlParams + [statusFilter: mode]).collect { it }.join('&')}" />
                                <g:set var="isActive" value="${statusFilterMode.toString() == mode?.toString()}" />
                                <a href="${href}" class="btn btn-sm btn-outline-secondary ${isActive ? 'active' : ''}" ${isActive ? 'aria-current="true"' : ''}>${mode.description}</a>
                            </g:each>
                        </div>

                        <cl:ifAdmin>
                            <div class="btn-group float-end" role="group" aria-label="Filter by activity">
                                <g:each in="${ProjectActiveFilterType.values()}" var="mode">
                                    <g:set var="href" value="?${(urlParams + [activeFilter: mode]).collect { it }.join('&')}" />
                                    <g:set var="isActive" value="${activeFilterMode.toString() == mode?.toString()}" />
                                    <a href="${href}" class="btn btn-outline-secondary btn-sm ${isActive ? 'active' : ''}" ${isActive ? 'aria-current="true"' : ''}>${mode.description}</a>
                                </g:each>
                            </div>
                        </cl:ifAdmin>
                    </div>
                </div>

                <g:set var="model" value="${[extraParams:[statusFilter: statusFilterMode?.toString(), activeFilter: activeFilterMode?.toString()]]}" />
                <g:if test="${params.mode == 'list'}">
                    <g:render template="/project/ProjectListDetailsView" model="${model}" />
                </g:if>
                <g:else>
                    <g:render template="/project/projectListThumbnailView" model="${model}"/>
                </g:else>

            </div>
            <div class="col-12 col-lg-12 col-xl-4">
                <g:render template="/leaderBoard/stats" model="[disableContribution: true]"/>
            </div>
        </div>
    </div>
</section>
<asset:javascript src="digivol-image-resize.js" asset-defer="" />
</body>
</html>