<%@ page import="au.org.ala.volunteer.UserService; au.org.ala.volunteer.ViewedTask; au.org.ala.volunteer.Task" %>

<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'task.label', default: 'Task')}"/>
    <title><cl:pageTitle title="Task saved"/></title>
    <asset:javascript src="amplify" asset-defer=""/>
    <asset:script type="text/javascript">
            $(document).ready(function () {
%{--                $("li#goBack button").click(function (e) {--}%
%{--                    e.preventDefault();--}%
%{--                    window.location.href = "${createLink(action: 'task', id: id, controller: 'transcribe', params: [mode: params.mode ?: ''])}";--}%
%{--                });--}%

%{--                $("li#projectHome button").click(function (e) {--}%
%{--                    e.preventDefault();--}%
%{--                    window.location.href = "${createLink(action: 'index', controller: 'project', id: taskInstance?.project?.id)}";--}%
%{--                });--}%

%{--                $("li#viewTask button").click(function (e) {--}%
%{--                    e.preventDefault();--}%
%{--                    window.location.href = "${createLink(controller: 'transcribe', action: 'showNextFromProject', id: taskInstance?.project?.id, params: [prevId: taskInstance?.id, mode: params.mode ?: ''])}";--}%
%{--                });--}%

%{--                $("li#viewStats button").click(function (e) {--}%
%{--                    e.preventDefault();--}%
%{--                    window.location.href = "${createLink(action: 'myStats', controller: 'user')}";--}%
%{--                });--}%

                // clear the temporarily saved state, now that it is known that the task was saved
                amplify.store("bvp_task_${taskInstance.id}", null);
            });
    </asset:script>
</head>

<body class="admin">

<cl:headerContent title="Transcription Saved" crumbLabel="What next?"/>
<div class="container">

    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-6">
            <!-- Confirmation Card -->
            <div class="card border-0 shadow-sm rounded-4 text-center p-4 p-md-5">
                <div class="card-body">

                    <!-- Success Icon Badge -->
                    <div class="d-inline-flex align-items-center justify-content-center bg-success-subtle text-success rounded-circle mb-4" style="width: 64px; height: 64px;">
                        <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="currentColor" class="bi bi-check-lg" viewBox="0 0 16 16">
                            <path d="M12.736 3.97a.733.733 0 0 1 1.047 0c.286.289.29.756.01 1.05L7.88 12.01a.733.733 0 0 1-1.065.02L3.217 8.384a.757.757 0 0 1 0-1.06.733.733 0 0 1 1.047 0l3.052 3.093 5.4-6.425z"/>
                        </svg>
                    </div>

                    <!-- Heading & Timestamp -->
                    <h1 class="h3 fw-bold mb-2">Transcription Saved</h1>
                    <p class="text-body-secondary mb-4">
                        Thank you! Your transcription was saved at <br class="d-none d-sm-inline">
                        <span class="fw-medium text-body"><g:formatDate date="${taskInstance.dateLastUpdated}"
                                                                        format="h:mm:ss a z 'on' d MMMM yyyy"/></span>.
                    </p>

                    <!-- Primary Call to Action -->
                    <div class="d-grid gap-2 col-sm-8 mx-auto mb-4">
                        <a href="${createLink(controller: 'transcribe', action: 'showNextFromProject', id: taskInstance?.project?.id, params: [prevId: taskInstance?.id, mode: params.mode ?: ''])}"
                           class="btn btn-primary btn-lg fw-medium shadow-sm">
                            Transcribe another task
                        </a>
                    </div>

                    <hr class="my-4 text-body-tertiary">

                    <!-- Secondary Navigation Links -->
                    <div class="d-flex flex-column flex-sm-row justify-content-center gap-3 small">
                        <a href="${createLink(action: 'task', id: id, controller: 'transcribe', params: [mode: params.mode ?: ''])}"
                           class="link-secondary link-offset-2 link-underline-opacity-25 link-underline-opacity-100-hover">
                            Return to the saved task
                        </a>
                        <span class="d-none d-sm-inline text-body-tertiary">&bull;</span>
                        <a href="${createLink(action: 'index', controller: 'project', id: taskInstance?.project?.id)}" class="link-secondary link-offset-2 link-underline-opacity-25 link-underline-opacity-100-hover">
                            Go to expedition landing page
                        </a>
                        <span class="d-none d-sm-inline text-body-tertiary">&bull;</span>
                        <a href="${createLink(action: 'myStats', controller: 'user')}" class="link-secondary link-offset-2 link-underline-opacity-25 link-underline-opacity-100-hover">
                            View My Stats
                        </a>
                    </div>

                </div>
            </div>
        </div>
    </div>










%{--    <div class="row">--}%
%{--        <div class="col-md-12">--}%
%{--            <div class="card">--}%
%{--                <div class="card-body">--}%
%{--                    <div class="lead">Thank you - your transcription was saved--}%
%{--                        <span id="dateSaved">at <g:formatDate date="${taskInstance.dateLastUpdated}"--}%
%{--                                                              format="h:mm:ss a z 'on' d MMMM yyyy"/>--}%
%{--                    </div>--}%

%{--                    <ul>--}%
%{--                        <li id="viewTask"><button class="btn btn-sm btn-primary" role="button" autofocus tabindex="1">Transcribe another task</button></li>--}%
%{--                        <li id="goBack"><button class="btn btn-link" tabindex="2">Return to the saved task</button></li>--}%
%{--                        <li id="projectHome"><button class="btn btn-link" tabindex="3">Go to expedition landing page</button></li>--}%
%{--                        <li id="viewStats"><button class="btn btn-link" tabindex="3">View My Stats</button></li>--}%
%{--                    </ul>--}%
%{--                </div>--}%
%{--            </div>--}%
%{--        </div>--}%
%{--    </div>--}%
</div>
</body>
</html>
