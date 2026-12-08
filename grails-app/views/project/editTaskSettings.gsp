<!doctype html>
<html>
<head>
    <meta name="layout" content="digivol-projectSettings"/>
    <title>Tasks</title>
</head>

<body>

<content tag="pageTitle">Tasks</content>
<content tag="adminButtonBar"></content>

<!-- 1. Status & Data Overview Grid -->
<div class="row g-3 mb-4">
    <!-- Loaded Tasks Metric -->
    <div class="col-md-3 col-sm-6">
        <div class="p-3 border rounded bg-body-tertiary h-100 d-flex flex-column justify-content-between">
            <span class="text-muted small text-uppercase fw-semibold">Loaded Tasks</span>
            <div class="fs-4 fw-bold mt-1">
                <a href="${createLink(controller: 'task', action: 'projectAdmin', id: projectInstance.id)}" class="text-decoration-none">
                    ${taskCount} <span class="fs-6 fw-normal text-muted">tasks</span>
                </a>
            </div>
        </div>
    </div>

    <!-- Disk Usage Metric -->
    <div class="col-md-4 col-sm-6">
        <div class="p-3 border rounded bg-body-tertiary h-100 d-flex flex-column justify-content-between">
            <div class="d-flex justify-content-between align-items-start">
                <span class="text-muted small text-uppercase fw-semibold">Disk Usage</span>
                <cl:ifSiteAdmin>
                    <a href="${createLink(controller: 'project', action: 'resetProjectSize', id: projectInstance.id)}" class="small text-decoration-none">
                        <i class="bi bi-arrow-clockwise me-1" aria-hidden="true"></i>Reset
                    </a>
                </cl:ifSiteAdmin>
            </div>
            <div class="fs-4 fw-bold mt-1 text-dark"><cl:formatFileSize size="${projectInstance.sizeInBytes}"/></div>
        </div>
    </div>

    <!-- NEW: Task Data File & Optional Columns -->
    <div class="col-md-5 col-12">
        <div class="p-3 border rounded bg-body-tertiary h-100 d-flex flex-column justify-content-between">
            <div class="d-flex justify-content-between align-items-center">
                <span class="text-muted small text-uppercase fw-semibold">Task Data File</span>
                <g:if test="${hasDataFile}">
                    <span class="badge text-bg-success"><i class="bi bi-check-lg me-1" aria-hidden="true"></i>Attached</span>
                </g:if>
                <g:else>
                    <span class="badge text-bg-secondary">None</span>
                </g:else>
            </div>

            <div class="mt-2">
                <g:if test="${hasDataFile}">
                    <div class="small text-truncate fw-medium text-dark mb-1" title="${dataFileName}">
                        <a href="${dataFileUrl}" class="text-decoration-none">
                            <i class="bi bi-file-earmark-excel text-muted me-1" aria-hidden="true"></i>${dataFileName ?: 'task_data.csv'}
                        </a>
                    </div>
                </g:if>
                <g:else>
                    <span class="text-muted small">No supplementary data file uploaded.</span>
                </g:else>
                <g:if test="${projectStagingProfile}">
                    <div class="d-flex flex-wrap gap-1 align-items-start mt-1 flex-wrap">
                        <span class="text-muted small me-1">Extra columns:</span>
                        <g:each in="${projectStagingProfile.fieldDefinitions.sort({ it.id })}" var="field">
                            <span class="badge bg-white text-dark border fw-normal font-monospace">${field.fieldName}</span>
                        </g:each>
                    </div>
                </g:if>
                <g:else>
                    <span class="text-muted small fst-italic">No optional data columns mapped</span>
                </g:else>
            </div>
        </div>
    </div>
</div>

<!-- 2. Task Management Workflows -->
<h6 class="text-muted text-uppercase small fw-semibold mb-2">Task Setup & Data</h6>
<div class="list-group">
    <!-- Upload Images / Create Tasks -->
    <div class="list-group-item d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 py-3">
        <div>
            <div class="fw-semibold">Image Staging</div>
            <div class="text-muted small">Upload images and create new tasks for this project.</div>
        </div>
        <a href="${createLink(controller: 'task', action: 'staging', params: [projectId: projectInstance.id])}" class="btn btn-primary text-nowrap">
            <i class="bi bi-image me-1" aria-hidden="true"></i> Load Tasks (Image Staging)
        </a>
    </div>

<g:if test="${currentlyLoading}">
    <!-- Upload progress -->
    <div class="list-group-item d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 py-3">
        <div>
            <div class="fw-semibold">View task load progress</div>
            <div class="text-muted small">Task load is currently in progress. View the progress of tasks currently being loaded.</div>
        </div>
        <a href="${createLink(controller: 'project', action: 'loadProgress', id: projectInstance.id)}" class="btn btn-outline-secondary text-nowrap">
            <i class="bi bi-upload me-1" aria-hidden="true"></i> View Load Progress
        </a>
    </div>
</g:if>

    <!-- Attach Data to Existing Tasks -->
    <div class="list-group-item d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 py-3">
        <div>
            <div class="fw-semibold">Task Data</div>
            <div class="text-muted small">Attach or update CSV metadata on existing tasks.</div>
        </div>
        <a href="${createLink(controller: 'task', action: 'loadTaskData', params: [projectId: projectInstance.id])}" class="btn btn-outline-secondary text-nowrap">
            <i class="bi bi-table me-1" aria-hidden="true"></i> Load Task Data
        </a>
    </div>
</div>

<content tag="pageFooterDanger">
    <div>
        <div class="fw-semibold text-danger-emphasis">Danger Zone</div>
        <div class="text-danger-emphasis small opacity-75">Permanently remove all tasks, transcriptions, and their associated images.</div>
    </div>
    <button type="button" class="btn btn-danger text-nowrap" id="btnDeleteAllTasks">
        <i class="bi bi-x-lg me-1" aria-hidden="true"></i> Delete All Tasks
    </button>
</content>





%{--    <div class="alert alert-warning">--}%
%{--        There are <strong>${taskCount}</strong> <a--}%
%{--            href="${createLink(controller: 'task', action: 'projectAdmin', id: projectInstance.id)}">tasks</a> loaded.<br />--}%
%{--        Current disk usage: <cl:formatFileSize size="${projectInstance.sizeInBytes}"/>--}%
%{--        <cl:ifSiteAdmin>- <a href="${createLink(controller: 'project', action: 'resetProjectSize', id: projectInstance.id)}">Reset disk usage</a></cl:ifSiteAdmin>--}%
%{--    </div>--}%

%{--    <div class="form-group">--}%
%{--        <label class="form-label fw-semibold col-md-5">Upload images and create new tasks</label>--}%

%{--        <div class="col-md-6">--}%
%{--            <a id="btnTaskStaging" class="btn btn-sm btn-primary"--}%
%{--               href="${createLink(controller: 'task', action: 'staging', params: [projectId: projectInstance.id])}">Load Tasks (Image Staging)</a>--}%
%{--        </div>--}%
%{--    </div>--}%

%{--    <g:if test="${currentlyLoading}">--}%
%{--    <div class="form-group">--}%
%{--        <label class="form-label fw-semibold col-md-5">View task load progress</label>--}%

%{--        <div class="col-md-6">--}%
%{--            <a class="btn btn-sm btn-outline-secondary"--}%
%{--               href="${createLink(controller: 'project', action: 'loadProgress', id: projectInstance.id)}">View progress</a>--}%
%{--        </div>--}%
%{--    </div>--}%
%{--    </g:if>--}%

%{--    <div class="form-group">--}%
%{--        <label class="form-label fw-semibold col-md-5">Attach new data to existing tasks</label>--}%

%{--        <div class="col-md-6" title="${currentlyLoading ? 'Tasks are currently loading, please wait for existing staged tasks to load before staging more tasks' : ''}">--}%
%{--            <a class="btn btn-sm btn-outline-secondary${currentlyLoading ? ' disabled' : ''}"--}%
%{--               href="${createLink(controller: 'task', action: 'loadTaskData', params: [projectId: projectInstance.id])}">Load Task Data</a>--}%
%{--        </div>--}%
%{--    </div>--}%

%{--    <div class="form-group">--}%
%{--        <label class="form-label fw-semibold col-md-5">Permanently remove all tasks and their images</label>--}%

%{--        <div class="col-md-6">--}%
%{--            <button id="btnDeleteAllTasks" class="btn btn-sm btn-danger"><i--}%
%{--                    class="bi bi-x-lg" aria-hidden="true"></i>&nbsp;Delete All Tasks</button>--}%
%{--        </div>--}%
%{--    </div>--}%

<asset:script type='text/javascript'>

    $(document).ready(function () {

        $("#btnDeleteAllTasks").click(function (e) {
            e.preventDefault();
            var opts = {
                url: "${createLink(action:'deleteAllTasksFragment', id: projectInstance.id)}",
                title: "Delete all tasks?"
            };
            bvp.showModal(opts);
        });
    });

</asset:script>

</body>
</html>
