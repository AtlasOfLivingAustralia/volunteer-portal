%{-- DEPRECATED --}%

<%@ page import="au.org.ala.volunteer.User; au.org.ala.volunteer.Task" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'task.label', default: 'Task')}"/>
    <title><g:message code="default.list.label" args="[entityName]"/></title>
</head>
<body>
<cl:headerContent title="Task List - ${projectInstance ? projectInstance?.featuredLabel : ''}"
                  selectedNavItem="expeditions">
    <%
        if (projectInstance) {
            pageScope.crumbs = [
                    [link: createLink(controller: 'project', action: 'list'), label: 'Expeditions'],
                    [link: createLink(controller: 'project', action: 'index', id: projectInstance?.id), label: projectInstance?.featuredLabel]
            ]
        }
    %>
</cl:headerContent>

<div class="container" role="main">
    <div class="card" style="margin-top: 2em;">
        <div class="card-body">
            <h4>Expedition Statistics</h4>
            <table class="table table-sm">
                <tr>
                    <th style="text-align: center;"><g:message code="project.stats.total-tasks" default="Total Tasks"/></th>
                    <th style="text-align: center;"><g:message code="project.stats.transcribed-tasks" default="Transcribed"/></th>
                    <th style="text-align: center;"><g:message code="project.stats.validated-tasks" default="Validated"/></th>
                    <th style="text-align: center;"><g:message code="project.stats.tasks-left" default="Tasks Left"/></th>
                    <th style="text-align: center;"><g:message code="project.stats.disk-usage" default="Total Disk Usage"/></th>
                </tr>
                <tr>
                    <td style="text-align: center;">${taskInstanceTotal}</td>
                    <td style="text-align: center;">${transcribedCount}</td>
                    <td style="text-align: center;">${validatedCount}</td>
                    <td style="text-align: center;">${taskInstanceTotal - transcribedCount}</td>
                    <td style="text-align: center;"><cl:formatFileSize size="${projectInstance?.sizeInBytes}"/></td>
                </tr>
            </table>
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
                            <i class="bi bi-search" aria-hidden="true"></i>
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
                        <g:link action="projectAdmin" id="${projectInstance.id}" class="btn btn-sm btn-outline-secondary ${params.mode != 'thumbs' ? 'active' : ''}" title="View task list" aria-label="View task list">
                            <i class="bi bi-list-ul" aria-hidden="true"></i>
                        </g:link>
                        <g:link action="projectAdmin" id="${projectInstance.id}" params="[mode: 'thumbs', max: 48]" class="btn btn-sm btn-outline-secondary ${params.mode == 'thumbs' ? 'active' : ''}" title="View task thumbnails" aria-label="View task thumbnails">
                            <i class="bi bi-grid-fill" aria-hidden="true"></i>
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
                <div class="col-md-12">
                    <table class="table table-sm table-striped table-hover task-table">
                        <thead>
                        <tr>

                            <g:sortableColumn property="id" title="${message(code: 'task.id.label', default: 'Id')}"
                                              params="${[q: params.q]}"/>

                            <g:sortableColumn property="externalIdentifier"
                                              title="${message(code: 'task.externalIdentifier.label', default: 'Image ID')}"
                                              params="${[q: params.q]}"/>

                            <th><span class=""><g:message code="transcription.fullyTranscribedBy.label" default="Fully Transcribed By" /></span></th>

                            <g:sortableColumn property="isValid" title="${message(code: 'task.isValid.label', default: 'Status')}"
                                              params="${[q: params.q]}" style="text-align: center;"/>

                            <th style="text-align: center;">Action</th>

                        </tr>
                        </thead>
                        <tbody>
                        <g:each in="${taskInstanceList}" status="i" var="taskInstance">
                            <tr class="${(i % 2) == 0 ? 'odd' : 'even'}">

                                <td><g:link controller="transcribe" action="task"
                                            id="${taskInstance.id}">${taskInstance.id}</g:link></td>

                                <td>${fieldValue(bean: taskInstance, field: "externalIdentifier")}</td>

                                <td>
                                    <g:set var="transcribers" value="${taskInstance.transcriptions*.fullyTranscribedBy}" />
                                    <g:if test="${transcribers}">
                                        <g:each in="${transcribers}" var="transcriber" status="j"><g:if test="${j != 0}">, </g:if><g:set var="thisUser" value="${User.findByUserId(transcriber)}"/><g:link controller="user" action="show" id="${thisUser?.id}"><cl:userDetails id="${transcriber}" displayName="true"/></g:link></g:each>
                                    </g:if>
                                </td>

                                <td style="text-align: center;">
                                    <g:if test="${taskInstance.isValid == true}">Validated</g:if>
                                    <g:elseif test="${taskInstance.isValid == false}">In Progress</g:elseif>
                                    <g:else>
                                        <g:if test="${taskInstance.isFullyTranscribed}">
                                            Transcribed
                                        </g:if>
                                        <g:else>
                                            New
                                        </g:else>
                                    </g:else>
                                </td>

                                <td style="text-align: center;">
                                    <g:if test="${taskInstance.isFullyTranscribed}">
                                        <g:link class="btn btn-sm btn-outline-secondary" controller="task" action="show"
                                                id="${taskInstance.id}" aria-label="View task"><i class="bi bi-eye-fill" aria-hidden="true"></i></g:link>
                                    </g:if>
                                    <g:else>
                                        <button class="btn btn-sm btn-outline-secondary" type="button"
                                                onclick="location.href = '${createLink(controller:'transcribe', action:'task', id:taskInstance.id)}'" aria-label="Transcribe task">
                                            <i class="bi bi-pencil-fill" aria-hidden="true"></i>
                                        </button>
                                    </g:else>
                                </td>

                            </tr>
                        </g:each>
                        </tbody>
                    </table>

                    <cl:paginate total="${taskInstanceTotal}" id="${params?.id}" params="${[q: params.q]}"/>

                </div>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">
    const BASE_URL = "${createLink(controller: 'task', action: 'list', id: projectInstance.id)}";
    const PAGE_PARAMS = ['q', 'mode', 'max', 'statusFilter'];

    $(document).ready(function () {
        $("#searchButton").click(function (e) {
            e.preventDefault();
            doSearch();
        });

        $("#projectAdminSearch").keyup(function (e) {
            if (e.keyCode === 13) {
                e.preventDefault();
                doSearch();
            }
        });

        $('.statusFilter').change(function() {
            const filter = $(this).val();
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {statusFilter: filter});
        });

});

function doSearch() {
    const query = $("#projectAdminSearch").val();
    window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {q: query});
}
</asset:script>

</body>
</html>
