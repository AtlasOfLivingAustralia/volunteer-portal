<%@ page import="au.org.ala.volunteer.ProjectActiveFilterType; au.org.ala.volunteer.ProjectStatusFilterType; au.org.ala.volunteer.Project" %>

<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'project.label', default: 'Project')}"/>
    <title><cl:pageTitle title="${g.message(code:"default.list.label", args:['Expedition'])}"/></title>
</head>

<body class="digivol">

    <cl:headerContent title="${message(code:'default.projectlist.label', default: "Volunteer for a virtual expedition")}" selectedNavItem="expeditions">
        ${numberOfUncompletedProjects} expeditions need your help. Join now!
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
                                    <span class="input-group-text bg-white border-end-0 text-muted"><i class="bi bi-search" aria-hidden="true"></i></span>
                                    <label class="visually-hidden" for="searchbox">Search Expeditions</label>
                                    <input type="text" class="form-control border-start-0 ps-0" placeholder="Search Expeditions..." id="searchbox">
                                </div>
                            </div>

                            <div class="col-md-3 pt-sm-2">
                                <div class="btn-group float-end" role="group" style="margin-right: -1rem;" aria-label="...">
                                    <a href="${createLink(action: 'list', params: queryStringParams + [mode: 'grid'])}"
                                       class="btn btn-outline-secondary btn-sm ${params.mode != 'grid' ? '' : 'active'}" aria-label="Grid view">
                                        <i class="bi bi-grid-fill " aria-hidden="true"></i>
                                    </a>
                                    <a href="${createLink(action:'list', params: queryStringParams)}"
                                       class="btn btn-outline-secondary btn-sm ${params.mode == 'grid' ? '' : 'active'}" aria-label="List view">
                                        <i class="bi bi-list-ul" aria-hidden="true"></i>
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
                                            <i class="bi bi-x-circle-fill pointer delete-search-keyword me-1" title="Remove Search Keyword Filter"></i><span id="searchKeywordBadgeText">${params.q}</span>
                                        </web:badge>
                                    </g:if>
                                    <g:if test="${params.tag}">
                                        <web:badge id="tagKeywordBadge" badge="project" class="ms-2" aria-label="Tag Keyword">
                                            <i class="bi bi-x-circle-fill pointer delete-tag-keyword me-1" title="Remove Tag Keyword Filter"></i><span id="tagKeywordBadgeText">${params.tag}</span>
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
                            <g:set var="urlParams" value="${[sort: params.sort ?: "", order: params.order ?: "", offset: 0, q: params.q ?: "", mode: params.mode ?: "", tag: params.tag ?: "", statusFilter:statusFilterMode, activeFilter: activeFilterMode]}" />

                            <div class="btn-group float-end d-none" role="group" aria-label="Filter by status" style="padding-right: 10px">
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

                    <g:set var="model" value="${[extraParams:[statusFilter: statusFilterMode?.toString(), activeFilter: activeFilterMode?.toString(), tag: params.tag ?: ""]]}" />
                    <g:if test="${params.mode == 'grid'}">
                        <g:render template="projectListThumbnailView" model="${model}"/>
                    </g:if>
                    <g:else>
                        <g:render template="ProjectListDetailsView" model="${model}" />
                    </g:else>
                </div>
                <div class="col-12 col-lg-12 col-xl-4">
                    <g:render template="/leaderBoard/stats" model="[disableContribution: true, disableForumActivity: true]"/>
                </div>
            </div>
        </div>
    </section>
<asset:javascript src="digivol-image-resize.js" asset-defer=""/>
<asset:script>

    $(function() {
        const PAGE_PARAMS = ['mode', 'tag', 'statusFilter', 'activeFilter', 'q'];
        const BASE_URL = "${createLink(controller: 'project', action: 'list')}";

        $('.delete-search-keyword').on('click', function (e) {
            e.preventDefault();
            $('#searchbox').val('');
            bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
        });

        $('.delete-tag-keyword').on('click', function (e) {
            e.preventDefault();
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {tag: ''});
        });

        $("#searchbox").on('keypress', function (e) {
            if (e.which === 13) {
                e.preventDefault();
                bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
            }
        });

        $("#searchForm").on('submit', function (e) {
            e.preventDefault();
            bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
        });

    });

</asset:script>
</body>
</html>
