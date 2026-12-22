%{--
    Shared header for every expedition settings page: title, status, Actions menu and tabs.
    Render it inside <cl:adminHeaderContent> with:
        <g:render template="/project/settingsHeader" model="[projectInstance: projectInstance]"/>
    The created-by and status markup is rebuilt from the rendered page. Check it against
    the old digivol-projectSettings layout, which holds the original code.
--}%
<div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-3">
    <div>
        <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
            <h1 class="h3 mb-0">${projectInstance.name}</h1>
            <g:if test="${projectInstance.inactive}">
                <span class="badge badge--inactive border border-orange rounded">Inactive</span>
            </g:if>
            <g:else>
                <span class="badge badge--validated border border-validated rounded">Active</span>
            </g:else>
        </div>
        <g:if test="${projectInstance.createdBy}">
            <p class="small text-muted mb-0">
                ${projectInstance.institution.name} |
                Created by <g:link controller="user" action="show" id="${projectInstance.createdBy.id}">${projectInstance.createdBy.displayName}</g:link>
                on <g:formatDate date="${projectInstance.dateCreated}" format="d MMMM yyyy"/>
            </p>
        </g:if>
    </div>

    <div class="dropdown">
        <button type="button" class="btn btn-outline-secondary dropdown-toggle" id="projectSettingsDropdownMenuButton"
                data-bs-toggle="dropdown" aria-expanded="false">
            <i class="bi bi-gear-fill me-1" aria-hidden="true"></i>Actions
        </button>
        <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="projectSettingsDropdownMenuButton">
            <li>
                <a id="btnToggleActivation" class="dropdown-item" href="#">
                    <i class="bi ${projectInstance.inactive ? 'bi-toggle-on' : 'bi-toggle-off'} me-2" aria-hidden="true"></i>${projectInstance.inactive ? 'Activate expedition' : 'Deactivate expedition'}
                </a>
            </li>
            <li><hr class="dropdown-divider"></li>
            <li>
                <g:link controller="task" action="projectAdmin" id="${projectInstance.id}" class="dropdown-item">
                    <i class="bi bi-share-fill me-2" aria-hidden="true"></i>Expedition administration
                </g:link>
            </li>
            <li>
                <g:link controller="project" action="index" id="${projectInstance.id}" class="dropdown-item">
                    <i class="bi bi-house-fill me-2" aria-hidden="true"></i>Expedition home page
                </g:link>
            </li>
            <li><hr class="dropdown-divider"></li>
            <li>
                <g:link controller="message" action="create" params="[projectId: projectInstance.id]" class="dropdown-item">
                    <i class="bi bi-envelope me-2" aria-hidden="true"></i>Send a message to volunteers
                </g:link>
            </li>
            <li><hr class="dropdown-divider"></li>
            <li>
                <a id="btnDeleteProject" href="#" class="dropdown-item text-danger">
                    <i class="bi bi-trash3 me-2" aria-hidden="true"></i>Delete expedition
                </a>
            </li>
        </ul>
    </div>
</div>

<g:set var="settingsTabs" value="${[
        [action: 'editGeneralSettings', label: 'General Settings'],
        [action: 'editBannerImageSettings', label: 'Expedition Image'],
        [action: 'editBackgroundImageSettings', label: 'Background Image'],
        [action: 'editPicklistSettings', label: 'Picklists'],
        [action: 'editTaskSettings', label: 'Tasks'],
        [action: 'editMapSettings', label: 'Map'],
        [action: 'editTutorialLinksSettings', label: 'Tutorial Information']
]}"/>
<g:set var="isTaskSettingsPage" value="${(controllerName == 'task' && actionName in ['staging', 'loadTaskData']) || (controllerName == 'project' && actionName == 'loadProgress')}"/>
<ul class="nav nav-tabs mb-4" aria-label="Expedition settings">
    <g:each in="${settingsTabs}" var="tab">
        <li class="nav-item">
            <g:if test="${actionName == tab.action || (tab.action == 'editTaskSettings' && isTaskSettingsPage)}">
                <g:link controller="project" action="${tab.action}" id="${projectInstance.id}" class="nav-link active" aria-current="page">${tab.label}</g:link>
            </g:if>
            <g:else>
                <g:link controller="project" action="${tab.action}" id="${projectInstance.id}" class="nav-link">${tab.label}</g:link>
            </g:else>
        </li>
    </g:each>
</ul>

<g:form name="activationForm" controller="project" action="update" method="post" class="d-none">
    <g:hiddenField name="id" value="${projectInstance.id}"/>
    <g:hiddenField name="inactive" value="${!projectInstance.inactive}"/>
</g:form>

<asset:script type="text/javascript">
    $(function () {
        $('#btnDeleteProject').click(function (e) {
            e.preventDefault();
            bvp.showModal({
                title: "Delete expedition '${projectInstance.name.encodeAsJavaScript()}'",
                url: "${createLink(controller: 'project', action: 'deleteProjectFragment', id: projectInstance.id)}"
            });
        });

        $('#btnToggleActivation').click(function (e) {
            e.preventDefault();
            $('#activationForm').submit();
        });
    });
</asset:script>
