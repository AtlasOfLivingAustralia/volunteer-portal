<nav class="navbar navbar-expand-lg navbar-light bg-white border-bottom shadow-sm py-2 px-4">
    <div class="container-fluid g-0">

        <!-- Left: Brand & Task Title Info -->
        <div class="d-flex align-items-center flex-wrap gap-3">
            <!-- Brand Logo (Single instance) -->
            <g:link uri="${grailsApplication.config.getProperty("grails.serverURL", String) ?: '/'}" class="navbar-brand digivol-logo me-2">
                <asset:image src="logoDigivol.png" class="d-block align-text-top bg-transparent"/>
            </g:link>

            <div class="vr d-none d-md-block text-muted"></div>

            <!-- Task Meta -->
            <g:if test="${taskInstance}">
            <div>
                <div class="d-flex align-items-center gap-2">
                    <h1 class="h6 mb-0 fw-bold text-primary mt-1">
                        <g:link controller="project" action="index" id="${taskInstance.project?.id}" target="_blank">${taskInstance.project?.name}</g:link>
                    </h1>
                    <div class="mt-1">
                        <web:badge class="bg-secondary-subtle text-muted font-monospace small ms-2">
                            <g:transcribeSubheadingLine task="${taskInstance}" recordValues="${recordValues}" sequenceNumber="${sequenceNumber}"/>
                        </web:badge>
                    </div>
                </div>
                <small class="text-muted text-truncate d-block mt-2" style="max-width: 500px;">
                    ${taskInstance?.externalIdentifier}
                </small>
            </div>
            </g:if>
            <g:else>
                <g:ifPageProperty name="page.includeBack">
                    <g:set var="includeBackGrey" value="${false}"/>
                    <g:ifPageProperty name="page.includeBackGrey" equals="true"><g:set var="includeBackGrey" value="${true}"/></g:ifPageProperty>
                    <a href="${g.pageProperty(name:'page.backHref')}" class="btn btn-outline-secondary transcription-back my-2 py-1">
                        <i class="bi bi-arrow-left" aria-hidden="true"></i>&nbsp;${g.pageProperty(name:'page.backText')}
                    </a>
                </g:ifPageProperty>
            </g:else>
        </div>

        <!-- Right: User Profile & Task Action Buttons -->
        <div class="d-flex align-items-center gap-2 mt-3 mt-lg-0">
            <!-- Tutorials & Forum -->
            <g:if test="${taskInstance}">
            <div class="btn-group btn-group-sm" role="group">
                <g:link class="btn btn-outline-secondary" controller="tutorials" action="index" params="${[institutionId: taskInstance?.project?.institution?.id]}" target="_blank">
                    View Tutorials
                </g:link>
                <vpf:taskTopicButton task="${taskInstance}" class="btn btn-sm btn-outline-secondary"/>
            </div>

            <button type="button" class="btn btn-sm btn-outline-danger" id="showNextFromProject" data-skip="true" data-container="body"
                    title="Skip to the next image">Skip</button>
            </g:if>

            <div class="vr mx-1"></div>

            <!-- Profile Dropdown -->
            <div class="dropdown">
                <button class="btn btn-sm btn-dark dropdown-toggle d-flex align-items-center gap-1" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                    <i class="bi bi-person-fill" aria-hidden="true"></i> My Profile
                </button>

                <g:render template="/layouts/profileDropDown" model="[layout: 'end']"/>
            </div>

        </div>

    </div>
</nav>