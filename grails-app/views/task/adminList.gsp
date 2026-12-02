<%@ page import="au.org.ala.volunteer.AchievementDescription" %>
<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <title>Expedition administration</title>
    <content tag="primaryColour">${projectInstance.institution?.themeColour}</content>
    <content tag="page"
</head>

<body class="admin">
    <cl:headerContent title="Expedition administration"
                      selectedNavItem="expeditions">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'project', action: 'list'), label: 'Expeditions'],
                    [link: createLink(controller: 'project', action: 'index', id: projectInstance?.id), label: projectInstance?.featuredLabel]
            ]
        %>
        <h2>
            ${projectInstance ? projectInstance.featuredLabel : 'Tasks'}

            <g:if test="${projectInstance.archived}"> <small><web:badge badge="archived" class="ms-2"><g:message code="status.archived" /></web:badge></small></g:if>
            <g:if test="${projectInstance.inactive}"> <small><web:badge badge="inactive" class="ms-2"><g:message code="status.inactive" /></web:badge></small></g:if>
        </h2>

        <div style="padding-bottom: 1em;">
            <cl:projectCreatedBy project="${projectInstance}" />
        </div>


            <div class="dropdown">
                <a class="btn btn-outline-secondary dropdown-toggle" id="taskAdminListDropdownMenuButton" data-bs-toggle="dropdown" href="#">
                    <i class="fa fa-cog"></i> Tools
                </a>
                <ul class="dropdown-menu">
                    <cl:ifAdmin>
                        <li>
                            <a href="${createLink(controller: 'project', action: 'edit', id: projectInstance.id)}" class="dropdown-item">
                                <i class="fa fa-pencil fa-fw"></i>&nbsp;Edit project</a>
                        </li>
                        <li class="dropdown-divider"></li>
                        <li>
                            <a href="${createLink(controller: 'institutionMessage', action: 'create', params: [projectId: projectInstance.id])}" class="dropdown-item">
                                <i class="fa fa-envelope-o fa-fw"></i>&nbsp;Send a message to Volunteers</a>
                        </li>
                        <li>
                            <a href="${createLink(controller: 'picklist', id: projectInstance.id)}" class="dropdown-item">
                                <i class="fa fa-list-alt fa-fw"></i>&nbsp;Manage picklists
                            </a>
                        </li>
                        <g:if test="${projectInstance.picklistInstitutionCode}">
                            <li class="dropdown-divider"></li>
                            <li>
                                <a href="${createLink(controller: 'projectTools', action: 'matchRecordedByIdFromPicklist', id: projectInstance.id)}" class="dropdown-item">
                                    <i class="fa fa-wrench fa-fw"></i>&nbsp;Update empty recordedByID values from picklist match
                                </a>
                            </li>
                        </g:if>
                        <li>
                            <a href="${createLink(controller: 'projectTools', action: 'reindexProjectTasks', id: projectInstance.id)}" class="dropdown-item">
                                <i class="fa fa-flag fa-fw"></i>&nbsp;Reindex tasks
                            </a>
                        </li>
                        <li class="dropdown-divider"></li>
                    </cl:ifAdmin>
                    <li>
                        <a href="${createLink(controller: 'user', action: 'myStats', id: userInstance.id, params: ['projectId': projectInstance.id])}" class="dropdown-item">
                            <i class="fa fa-signal fa-fw"></i>&nbsp;View my stats for this project
                        </a>
                    </li>
                    <li>
                        <a href="${createLink(controller: 'institution', action: 'index', id: projectInstance.institution.id)}" class="dropdown-item">
                            <i class="fa fa-building fa-fw"></i>&nbsp;View Institution page
                        </a>
                    </li>
                    <cl:ifAdmin>
                        <li class="dropdown-divider"></li>
                        <li><a href="#" id="btnExportAll" class="dropdown-item"><i class="fa fa-download fa-fw"></i>&nbsp;Export all tasks</a></li>
                        <li><a href="#" id="btnExportTranscribed" class="dropdown-item"><i class="fa fa-download fa-fw"></i>&nbsp;Export transcribed tasks</a></li>
                        <li><a href="#" id="btnExportValidated" class="dropdown-item"><i class="fa fa-download fa-fw"></i>&nbsp;Export validated tasks</a></li>
                    </cl:ifAdmin>
                </ul>
            </div>
    </cl:headerContent>
<div class="container" role="main">
    <div class="card">
        <div class="card-body">
            <h4>Expedition Statistics</h4>

            <div class="row row-cols-1 row-cols-sm-3 row-cols-lg-5 g-3 project-stat-cards">
                <div class="col mt-0">
                    <div class="card project-stat-card text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${taskInstanceTotal}</div>
                            <div class="project-stat-label"><g:message code="project.stats.total-tasks" default="Total Tasks"/></div>
                        </div>
                    </div>
                </div>
                <div class="col mt-0">
                    <div class="card project-stat-card text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${transcribedCount}</div>
                            <div class="project-stat-label"><g:message code="project.stats.transcribed-tasks" default="Transcribed"/></div>
                        </div>
                    </div>
                </div>
                <div class="col mt-0">
                    <div class="card project-stat-card text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${validatedCount}</div>
                            <div class="project-stat-label"><g:message code="project.stats.validated-tasks" default="Validated"/></div>
                        </div>
                    </div>
                </div>
                <div class="col mt-0">
                    <div class="card project-stat-card text-center">
                        <div class="card-body">
                            <div class="project-stat-value">${taskInstanceTotal - transcribedCount}</div>
                            <div class="project-stat-label"><g:message code="project.stats.tasks-left" default="Tasks Left"/></div>
                        </div>
                    </div>
                </div>
                <div class="col mt-0">
                    <div class="card project-stat-card text-center">
                        <div class="card-body">
                            <div class="project-stat-value"><cl:formatFileSize size="${projectInstance?.sizeInBytes}"/></div>
                            <div class="project-stat-label"><g:message code="project.stats.disk-usage" default="Total Disk Usage"/></div>
                        </div>
                    </div>
                </div>
            </div>

%{--            <table class="table table-sm">--}%
%{--                <tr>--}%
%{--                    <th style="text-align: center;"><g:message code="project.stats.total-tasks" default="Total Tasks"/></th>--}%
%{--                    <th style="text-align: center;"><g:message code="project.stats.transcribed-tasks" default="Transcribed"/></th>--}%
%{--                    <th style="text-align: center;"><g:message code="project.stats.validated-tasks" default="Validated"/></th>--}%
%{--                    <th style="text-align: center;"><g:message code="project.stats.tasks-left" default="Tasks Left"/></th>--}%
%{--                    <th style="text-align: center;"><g:message code="project.stats.disk-usage" default="Total Disk Usage"/></th>--}%
%{--                </tr>--}%
%{--                <tr>--}%
%{--                    <td style="text-align: center;">${taskInstanceTotal}</td>--}%
%{--                    <td style="text-align: center;">${transcribedCount}</td>--}%
%{--                    <td style="text-align: center;">${validatedCount}</td>--}%
%{--                    <td style="text-align: center;">${taskInstanceTotal - transcribedCount}</td>--}%
%{--                    <td style="text-align: center;"><cl:formatFileSize size="${projectInstance?.sizeInBytes}"/></td>--}%
%{--                </tr>--}%
%{--            </table>--}%
        </div>
    </div>
    <div class="card">
        <div class="card-body">
            <div class="row">
                <div class="col-md-4">
                    <div class="input-group">
                        <label class="visually-hidden" for="projectAdminSearch">Search tasks</label>
                        <input class="form-control" type="text" name="projectAdminSearch"
                               id="projectAdminSearch" value="${params.q}"
                               placeholder="Search tasks..."
                               size="60"/>
                        <button class="btn btn-sm btn-primary" id="searchButton" type="button">
                            <i class="fa fa-search" aria-hidden="true"></i>
                            <span class="visually-hidden">Search</span>
                        </button>
                    </div>
                </div>
                <div class="col-md-4">
                    <g:select class="form-select statusFilter" name="statusFilter" from="${statusFilterList}"
                              optionKey="key" optionValue="value"
                              value="${params?.statusFilter}" noSelection="['':'All tasks']" />

                </div>
                <div class="col-md-2">
                    <a class="btn btn-sm btn-outline-secondary"
                        href="${createLink(controller: 'task', action: 'projectAdmin', id: projectInstance.id)}">Reset</a>
                </div>
                <div class="col-md-2">
                    <div class="btn-group btn-group-sm float-end">
                        <g:link action="projectAdmin" id="${projectInstance.id}" class="btn btn-sm btn-outline-secondary ${params.mode != 'thumbs' ? 'active' : ''}" title="View task list">
                            <i class="fa fa-th-list"></i>
                        </g:link>
                        <g:link action="projectAdmin" id="${projectInstance.id}" params="[mode: 'thumbs', max: 48]" class="btn btn-sm btn-outline-secondary ${params.mode == 'thumbs' ? 'active' : ''}" title="View task thumbnails">
                            <i class="fa fa-th"></i>
                        </g:link>
                    </div>
                </div>
            </div>
            <div class="row">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    ${taskQueryTotal ?: 0} Tasks found.
                </div>
            </div>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <g:if test="${params.mode == 'thumbs'}">
                        <g:render template="taskListThumbs"/>
                    </g:if>
                    <g:else>
                        <g:render template="taskListTable"/>
                    </g:else>
                </div>
            </div>
        </div>
    </div>
</div>

<asset:javascript src="amplify" asset-defer=""/>
<asset:script type="text/javascript">
    $(document).ready(function () {
        const BASE_URL = "${createLink(controller: 'task', action: 'projectAdmin', id: projectInstance.id)}";
        const PAGE_PARAMS = ['q', 'mode', 'max', 'offset', 'statusFilter', 'sort', 'order'];

        $(".lastViewedTask").click(function(e) {
            e.preventDefault();
            var viewedTaskId = $(this).attr("viewedTaskId");
            if (viewedTaskId) {
                var options = {
                    title: "Last view for task",
                    url: "${createLink(action: 'viewedTaskFragment').encodeAsJavaScript()}?viewedTaskId=" + viewedTaskId
                };
                bvp.showModal(options);
            }
        });

        $("#searchButton").click(function (e) {
            e.preventDefault();
            bvp.doSearch('projectAdminSearch', BASE_URL, PAGE_PARAMS);
        });

        $("#projectAdminSearch").keyup(function (e) {
            if (e.keyCode === 13) {
                e.preventDefault();
                bvp.doSearch('projectAdminSearch', BASE_URL, PAGE_PARAMS);
            }
        });

        $('.statusFilter').change(function() {
            let filter = $(this).val();

            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {statusFilter: filter});
%{--            --}%
%{--            var url = "${createLink(controller: 'task', action: 'projectAdmin', id: projectInstance.id)}?";--}%
%{--        <g:if test="${params.q}">--}%
%{--            url += "q=${params.q}&";--}%
%{--        </g:if>--}%
%{--        <g:if test="${params.mode}">--}%
%{--            url += "mode=${params.mode}&max=${params.max}&";--}%
%{--        </g:if>--}%
%{--            url += "statusFilter=" + filter;--}%

%{--            window.location = url;--}%
        });

        $("#btnExportAll").click(function(e) {
            e.preventDefault();
            const options = {
                title:'Export all tasks',
                url:"${createLink(action: "exportOptionsFragment", params: [exportCriteria: 'all', projectId: projectInstance.id]).encodeAsJavaScript()}"
            };
            bvp.showModal(options);
        });

        $("#btnExportTranscribed").click(function(e) {
            e.preventDefault();
            const options = {
                title:'Export transcribed tasks',
                url:"${createLink(action: "exportOptionsFragment", params: [exportCriteria: 'transcribed', projectId: projectInstance.id]).encodeAsJavaScript()}"
            };
            bvp.showModal(options);
        });

        $("#btnExportValidated").click(function(e) {
            e.preventDefault();
            const options = {
                title:'Export validated tasks',
                url:"${createLink(action: "exportOptionsFragment", params: [exportCriteria: 'validated', projectId: projectInstance.id]).encodeAsJavaScript()}"
            };
            bvp.showModal(options);
        });

<g:if test="${params.lastTaskId}">
        amplify.store("bvp_task_${params.lastTaskId}", null);
</g:if>

    }); // end .ready()

    function validateInSeparateWindow(taskId) {
        window.open("${createLink(controller: 'validate', action: 'task').encodeAsJavaScript()}/" + taskId, "bvp_validate_window");
    }
</asset:script>
</body>
</html>