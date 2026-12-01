<%@ page import="au.org.ala.volunteer.Task" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'task.label', default: 'Task')}"/>
    <title>Thank you - we are done for now!</title>
    <asset:javascript src="amplify" asset-defer=""/>
    <asset:script type="text/javascript">
            $(document).ready(function () {
                // clear the temporarily saved state, now that it is known that the task was saved
                amplify.store("bvp_task_${taskInstance?.id}", null);
        <g:if test="${complete}">
            amplify.store("bvp_task_${complete}", null);
        </g:if>
        });
    </asset:script>

</head>

<body class="admin  ">

<cl:headerContent title="Thank you - we are done for now !" crumbLabel="Thanks - we're done!"/>

<div class="container">

    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-6">

            <!-- Empty Queue / Completion Card -->
            <div class="card border-0 shadow-sm rounded-4 text-center p-4 p-md-5">
                <div class="card-body">

                    <!-- Icon Badge (Neutral / Celebratory Accent) -->
                    <div class="d-inline-flex align-items-center justify-content-center bg-primary-subtle text-primary rounded-circle mb-4" style="width: 64px; height: 64px;">
                        <svg xmlns="http://www.w3.org/2000/svg" width="30" height="30" fill="currentColor" class="bi bi-check2-all" viewBox="0 0 16 16">
                            <path d="M12.354 4.354a.5.5 0 0 0-.708-.708L5 10.293 1.854 7.146a.5.5 0 1 0-.708.708l3.5 3.5a.5.5 0 0 0 .708 0zm-4.208 7-.896-.897.707-.707.543.543 6.646-6.647a.5.5 0 0 1 .708.708l-7 7a.5.5 0 0 1-.708 0"/>
                            <path d="m5.354 7.146.896.897-.707.707-.897-.896a.5.5 0 1 1 .708-.708"/>
                        </svg>
                    </div>

                    <!-- Heading & Explanation -->
                    <h1 class="h3 fw-bold mb-2">Thank you - we are done for now!</h1>
                    <p class="text-body-secondary mb-4">
                        There are currently no new tasks ready to transcribe. Please check back later for more transcription tasks, or explore other active expeditions.
                    </p>

                    <!-- Primary & Secondary Actions -->
                    <div class="d-grid gap-2 d-sm-flex justify-content-sm-center mb-4">
                        <a href="${createLink(controller: 'project', action: 'index', id: project?.id)}" class="btn btn-primary btn-lg px-4 fw-medium shadow-sm">
                            Go to expedition home page
                        </a>
                        <a href="${createLink(action: 'myStats', controller: 'user')}" class="btn btn-outline-secondary btn-lg px-4">
                            View My Stats
                        </a>
                    </div>

                    <hr class="my-4 text-body-tertiary">

                    <!-- Subtle Footer Link -->
                    <div class="small">
                        <a href="${createLink(controller: 'project', action: 'list')}" class="link-secondary link-offset-2 link-underline-opacity-25 link-underline-opacity-100-hover">
                            Browse other expeditions
                        </a>
                    </div>

                </div>
            </div>

        </div>
    </div>





</div>
</body>
</html>
