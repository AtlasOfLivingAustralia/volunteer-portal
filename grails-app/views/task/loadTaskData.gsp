<%@ page import="au.org.ala.volunteer.Task" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Task Data ${projectInstance.name}"/></title>
</head>

<body>

<cl:adminHeaderContent title="Edit Expedition" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage Expeditions')],
                [link: createLink(controller: 'project', action: 'index', id: projectInstance.id), label: projectInstance.name]
        ]
    %>
    <g:render template="/project/settingsHeader" model="[projectInstance: projectInstance]"/>
</cl:adminHeaderContent>

<cl:globalErrors bean="${projectInstance}"/>

<div class="card shadow-sm mb-4">
    <div class="card-header bg-body-tertiary d-flex flex-wrap align-items-center justify-content-between gap-2">
        <div class="d-flex align-items-center gap-2">
            <i class="bi bi-file-earmark-spreadsheet fs-5 text-primary" aria-hidden="true"></i>
            <h2 class="h6 my-0">Field Values Data File</h2>
            <g:if test="${hasDataFile}">
                <span class="badge text-bg-success">Uploaded</span>
            </g:if>
        </div>
        <a href="${createLink(controller: 'project', action: 'editTaskSettings', id: projectInstance.id)}" class="btn btn-outline-secondary btn-sm">
            <i class="bi bi-arrow-left me-1" aria-hidden="true"></i>Back to Task Settings
        </a>
    </div>

    <div class="card-body">
        <p>
            Upload a CSV file containing task data for this expedition. The task data will be matched to existing tasks
            in the expedition based on the task filename or 'External ID'.<br/>
            The first row of the file should contain column headers, and subsequent rows should contain task data.<br/>
            The first value or column should be the "filename" or "externalId", followed by the field values to be
            loaded into the tasks. The column headers should match the field names defined in the expedition's template.
        </p>
        <g:if test="${hasDataFile}">
            <p class="text-body-secondary mb-3">
                A data file has been uploaded for this expedition. Review the preview below, then load the values into tasks.
            </p>
            <div class="d-flex flex-wrap align-items-center justify-content-between gap-2">
                <div class="d-flex flex-wrap gap-2">
                    <a href="${createLink(action: 'processTaskDataLoad', params: [projectId: projectInstance.id])}" class="btn btn-primary">
                        Load Task Data into Expedition
                    </a>
                    <a href="${dataFileUrl}" class="btn btn-outline-secondary">
                        View Data File
                    </a>
                </div>

                <button type="button" class="btn btn-outline-danger" id="remove-data-file-button">
                    Remove Data File
                </button>
            </div>
        </g:if>
        <g:else>
            <g:form controller="task" action="uploadTaskDataFile" method="post" enctype="multipart/form-data">
                <label class="form-label fw-bold" for="dataFile">Data file</label>
                <div class="input-group">
                    <input type="file" class="form-control" name="dataFile" id="dataFile" accept=".csv,text/csv,text/plain"/>
                    <g:submitButton class="btn btn-secondary" name="Upload Data File"/>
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
    <div class="card shadow-sm" id="task-data-preview">
        <div class="card-header bg-body-tertiary d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-table text-secondary" aria-hidden="true"></i>
                <h2 class="h6 my-0">Task Data Preview</h2>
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
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                <tr class="small text-uppercase text-muted">
                    <th scope="col">Task Id</th>
                    <th scope="col">External Id</th>
                    <g:each in="${columnNames}" var="columnName">
                        <th scope="col">${columnName}</th>
                    </g:each>
                </tr>
                </thead>
                <tbody>
                <g:each in="${fieldValues.keySet()}" var="externalId">
                    <g:set var="valueMap" value="${fieldValues[externalId]}"/>
                    <g:set var="taskInstance"
                           value="${Task.findByExternalIdentifierAndProject(externalId, projectInstance)}"/>
                    <tr class="${taskInstance ? 'existingTask' : 'noExistingTask'}">
                        <td>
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

        let removeDataFileButton = document.getElementById('remove-data-file-button');
        if (removeDataFileButton) {
            removeDataFileButton.addEventListener('click', function () {
                bvp.confirm('Are you sure you want to remove the uploaded data file?', function () {
                    window.location.href = "${createLink(action: 'clearTaskDataFile', params: [projectId: projectInstance.id])}";
                });
            });
        }
    });

</asset:script>

</body>
</html>
