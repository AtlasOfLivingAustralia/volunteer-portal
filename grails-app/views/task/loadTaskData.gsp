<%@ page import="au.org.ala.volunteer.Task" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="admin.label" default="Administration"/></title>
</head>

<body class="admin">

<cl:headerContent title="Load Task Data" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'project', action: 'index', id: projectInstance.id), label: projectInstance.featuredLabel],
                [link: createLink(controller: 'project', action: 'editTaskSettings', id: projectInstance.id), label: "Edit Project"]
        ]
    %>
</cl:headerContent>

<div class="container">

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-body-tertiary d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-file-earmark-spreadsheet fs-5 text-primary"></i>
                <h2 class="h6 my-0">Field Values Data File</h2>
                <g:if test="${hasDataFile}">
                    <span class="badge text-bg-success">Uploaded</span>
                </g:if>
            </div>
%{--            <span class="text-body-secondary small">Expedition task field mapping</span>--}%
            <a href="${createLink(controller: 'project', action: 'editTaskSettings', id: projectInstance.id)}" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i>Back to Task Settings
            </a>
        </div>

        <div class="card-body">
            <p>
                Upload a CSV file containing task data for this expedition. The task data will be matched to existing tasks
                in the expedition based on the task filename or 'External ID'.<br />
                The first row of the file should contain column headers, and subsequent rows should contain task data. <br/>
                The first value or column should be the "filename" or "externalId", followed by the field values to be
                loaded into the tasks. The column headers should match the field names defined in the expedition's template.
            </p>
            <g:if test="${hasDataFile}">
                <p class="text-body-secondary mb-3">
                    A data file has been uploaded for this expedition. Review the preview below, then load the values into tasks.
                </p>
                <div class="d-flex flex-wrap align-items-center justify-content-between gap-2">
                    <div class="d-flex flex-wrap gap-2">
                        <!-- Primary action -->
%{--                        <form action="..." method="post" class="d-inline">--}%
                            <a href="${createLink(action: 'processTaskDataLoad', params: [projectId: projectInstance.id])}" class="btn btn-primary">
                                Load Task Data into Expedition
                            </a>
%{--                        </form>--}%

                        <!-- Secondary inspection action -->
                        <a href="${dataFileUrl}" class="btn btn-outline-secondary">
                            View Data File
                        </a>
                    </div>

                    <!-- Destructive action separated on the right -->
                    <button type="button"
                            class="btn btn-outline-danger" id="remove-data-file-button">
                        Remove Data File
                    </button>
                </div>
            </g:if>
            <g:else>
                <g:form controller="task" action="uploadTaskDataFile" method="post" enctype="multipart/form-data">
                    <label class="form-label fw-semibold" for="dataFile">Data file</label>
                    <div class="input-group">
                        <input type="file" class="form-control" name="dataFile" id="dataFile" accept=".csv,text/csv,text/plain"/>
                        <g:submitButton class="btn btn-sm btn-secondary" name="Upload Data File"/>
                    </div>
                    <div class="form-text">
                        <g:message code="file.upload.allowed.image.types" args="['CSV, TXT', '20MB']"/>
                    </div>
                    <g:hiddenField name="projectId" value="${projectInstance.id}"/>
                </g:form>
            </g:else>
        </div>
    </div>

    <g:if test="${hasDataFile}">
        <!-- 2. Task Data Preview -->
        <div class="card shadow-sm" id="task-data-preview">
            <div class="card-header bg-body-tertiary d-flex flex-wrap align-items-center justify-content-between gap-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="bi bi-table text-secondary"></i>
                    <h3 class="h6 my-0">Task Data Preview</h3>
                </div>

                <div class="d-flex flex-wrap gap-2 small">
                    <span class="badge rounded text-bg-light border text-dark">
                        Previewing ${fieldValues.size()} rows
                    </span>
                    <web:badge badge="unassigned" class="border border-danger me-1">
                        <span id="unmatched-task-count">0</span> unmatched tasks
                    </web:badge>
                </div>
            </div>

            <div class="table-responsive">
                <table class="table table-hover align-middle border-top">
                    <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-muted border-bottom">
                        <th style="text-align: left">Task Id</th>
                        <th style="text-align: left">External Id</th>
                        <g:each in="${columnNames}" var="columnName">
                            <th style="text-align: left">${columnName}</th>
                        </g:each>
                    </tr>
                    </thead>
                    <tbody class="fs-7">
                    <g:each in="${fieldValues.keySet()}" var="externalId">
                        <g:set var="valueMap" value="${fieldValues[externalId]}"/>
                        <g:set var="taskInstance"
                               value="${Task.findByExternalIdentifierAndProject(externalId, projectInstance)}"/>
                        <tr class="${taskInstance ? 'existingTask' : 'noExistingTask'}">
                            <td>
                                <g:set var="taskInstance"
                                       value="${Task.findByExternalIdentifierAndProject(externalId, projectInstance)}"/>
                                <g:if test="${taskInstance}">
                                    <a href="${createLink(controller: 'task', action: 'show', id: taskInstance.id)}" class="task-matched">${taskInstance.id}</a>
                                </g:if>
                                <g:else>
                                    <web:badge badge="unassigned" class="border border-danger me-1 task-unmatched">
                                        <i class="bi bi-exclamation-triangle me-1"></i>No task found!
                                    </web:badge>
                                </g:else>
                            </td>
                            <td>${externalId}</td>
                            <g:each in="${columnNames}" var="columnName">
                                <td>${valueMap[columnName]}</td>
                            </g:each>
                        </tr>
                    </g:each>
                    </tbody>
                </table>
            </div>
        </div>
    </g:if>
</div>

<asset:script>

    document.addEventListener('DOMContentLoaded', function () {
        let unmatchedCount = 0;
        let matched = document.querySelector('#task-data-preview') !== null;
        document.querySelectorAll('.task-unmatched').forEach(function (element) {
            unmatchedCount++;
        });
        if (matched) {
            document.getElementById('unmatched-task-count').textContent = "" + unmatchedCount;
        }

        document.getElementById('remove-data-file-button').addEventListener('click', function () {
            bvp.confirm('Are you sure you want to remove the uploaded data file?', function () {
                window.location.href = "${createLink(action: 'clearTaskDataFile', params: [projectId: projectInstance.id])}";
            });
        });
    });

</asset:script>

</body>
</html>
