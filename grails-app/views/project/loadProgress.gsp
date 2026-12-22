<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Task Loading Progress ${projectInstance.name}"/></title>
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

<section class="card shadow-sm">
    <div class="card-header bg-light d-flex flex-wrap justify-content-between align-items-center gap-2">
        <h2 class="fs-6 fw-bold mb-0">Task loading progress</h2>
        <g:link controller="project" action="editTaskSettings" id="${projectInstance.id}" class="btn btn-outline-secondary btn-sm">
            <i class="bi bi-arrow-left me-1" aria-hidden="true"></i>Back to Task Settings
        </g:link>
    </div>
    <div class="card-body">
        <div class="alert alert-info">
            Staged tasks are loaded in batches of ${grailsApplication.config.getProperty('digivol.ingest.queue.size', Integer, 200)} at a time and share a queue with all other projects. If other projects are loading at the same time, you may not see progress on your project for a while.
        </div>
        <div id="load-progress-error" class="alert alert-danger d-none" role="alert">
            Unable to update task loading progress. Retrying in 15 seconds.
        </div>
        <div id="load-progress" aria-live="polite">
            <p class="text-muted mb-0">Loading progress...</p>
        </div>
    </div>
</section>

<script id="load-progress-template" type="text/x-handlebars">
    <div id="load-progress" aria-live="polite">
        <div class="d-flex flex-wrap justify-content-between gap-2 mb-2">
            <span class="fw-bold">{{statusMessage}}</span>
            {{#hasBaseline}}<span>{{progressPercent}}%</span>{{/hasBaseline}}
        </div>
        <div class="progress mb-2" role="progressbar" aria-label="Task processing progress since this page was opened"
             aria-valuemin="0" aria-valuemax="100" aria-valuenow="{{progressPercent}}">
            <div class="progress-bar{{#hasErrors}} bg-warning{{/hasErrors}}" style="width: {{progressPercent}}%"></div>
        </div>
        <p class="small text-muted">Progress is measured from the first status received while this page is open and resets if the queue grows. Processed tasks include failures.</p>
        <table class="table mb-0">
            <tr>
                <th scope="row">Tasks remaining</th>
                <td>{{remaining}}</td>
            </tr>
            <tr>
                <th scope="row">Time started</th>
                <td>{{timeStartedFormatted}}</td>
            </tr>
            <tr>
                <th scope="row">Estimated time of completion</th>
                <td>{{finishEstimate}}</td>
            </tr>
            <tr>
                <th scope="row">Tasks being retried</th>
                <td>{{retryCount}}</td>
            </tr>
            <tr>
                <th scope="row" class="align-middle">Errors</th>
                <cl:ifSiteAdmin>
                    <td class="d-flex justify-content-between align-items-center">
                        {{errorCount}}
                        <a href="${createLink(controller: 'task', action: 'manageProjectTaskUploads')}" class="btn btn-outline-secondary btn-sm ms-2">
                            <i class="bi bi-exclamation-triangle me-1" aria-hidden="true"></i>View errors
                        </a>
                    </td>
                </cl:ifSiteAdmin>
                <cl:ifNotSiteAdmin>
                    <td>{{errorCount}}</td>
                </cl:ifNotSiteAdmin>
            </tr>
        </table>
    </div>
</script>

<asset:javascript src="load-progress.js" asset-defer="" />
<asset:script  type='text/javascript'>
    jQuery(function() {
        loadProgress({
            loadProgressUrl: "${createLink(controller: 'ajax', action: 'loadProgress', id: projectInstance.id)}"
        });
    });
</asset:script>
</body>
</html>
