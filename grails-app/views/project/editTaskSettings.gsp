<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Edit Expedition ${projectInstance.name}"/></title>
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

<div class="row g-3 mb-4">
    <div class="col-md-3 col-sm-6">
        <section class="card shadow-sm h-100">
            <div class="card-body d-flex flex-column justify-content-between">
                <span class="text-muted small text-uppercase fw-semibold">Loaded Tasks</span>
                <div class="fs-4 fw-bold mt-1">
                    <a href="${createLink(controller: 'task', action: 'projectAdmin', id: projectInstance.id)}" class="text-decoration-none">
                        ${taskCount} <span class="fs-6 fw-normal text-muted">tasks</span>
                    </a>
                </div>
            </div>
        </section>
    </div>

    <div class="col-md-4 col-sm-6">
        <section class="card shadow-sm h-100">
            <div class="card-body d-flex flex-column justify-content-between">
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
        </section>
    </div>

    <div class="col-md-5 col-12">
        <section class="card shadow-sm h-100">
            <div class="card-body">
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
                        <div class="d-flex flex-wrap gap-1 align-items-start mt-1">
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
        </section>
    </div>
</div>

<section class="card shadow-sm mb-4">
    <h2 class="card-header bg-light fs-6 fw-bold mb-0">Task setup &amp; data</h2>
    <div class="list-group list-group-flush">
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
</section>

<section class="card border-danger-subtle shadow-sm">
    <h2 class="card-header bg-danger-subtle text-danger-emphasis fs-6 fw-bold mb-0">Danger zone</h2>
    <div class="card-body d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
        <div>
            <div class="fw-semibold text-danger-emphasis">Delete all tasks</div>
            <div class="text-danger-emphasis small opacity-75">Permanently remove all tasks, transcriptions, and their associated images.</div>
        </div>
        <button type="button" class="btn btn-danger text-nowrap" id="btnDeleteAllTasks">
            <i class="bi bi-x-lg me-1" aria-hidden="true"></i> Delete All Tasks
        </button>
    </div>
</section>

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
