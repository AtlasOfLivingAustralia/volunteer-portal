<g:applyLayout name="${grailsApplication.config.getProperty('ala.skin', String)}">
<head>
    <title><cl:pageTitle title="Edit Expedition ${projectInstance?.name}"/></title>
    <g:layoutHead/>
    <content tag="primaryColour">${projectInstance.institution?.themeColour}</content>
</head>

<body class="admin">

<g:hasErrors bean="${projectInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: projectInstance, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Expedition could not be updated', args: [entityName, projectInstance?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Expedition. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div class="container">

    <cl:headerContent hideTitle="${true}" title="${message(code: 'default.project.label', default: 'Edit Expedition')}" selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                    [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage expeditions')],
                    [link: createLink(controller: 'project', action: 'index', id: projectInstance.id), label: projectInstance.featuredLabel ?: ""]
            ]
        %>
        <h1>Expedition Settings - ${projectInstance.name}</h1>
        <h2><g:if test="${projectInstance.archived}"> <small><web:badge badge="archived"><g:message code="status.archived" /></web:badge></small></g:if>
            <g:if test="${projectInstance.inactive}"> <small><web:badge badge="inactive"><g:message code="status.inactive" /></web:badge></small></g:if></h2>
        <cl:projectCreatedBy project="${projectInstance}" />
    </cl:headerContent>

    <div class="card">
        <div class="card-body">
            <div class="row g-2">
                <div class="col-md-3">
                    <ul class="list-group">
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editGeneralSettings', id: projectInstance.id)}"
                                title="General Settings"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editBannerImageSettings', id: projectInstance.id)}"
                                title="Expedition Image"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editBackgroundImageSettings', id: projectInstance.id)}"
                                title="Expedition Background Image"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editPicklistSettings', id: projectInstance.id)}"
                                title="Picklists"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editTaskSettings', id: projectInstance.id)}"
                                title="Tasks"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editMapSettings', id: projectInstance.id)}"
                                title="Map"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'project', action: 'editTutorialLinksSettings', id: projectInstance.id)}"
                                title="Tutorial Information"/>
                    </ul>
                </div>

                <div class="col-md-9">
                    <div class="card subpanel">
                        <div class="admin-card-header card-header text-end" >
                            <h4 class="float-start mb-2"><g:pageProperty name="page.pageTitle"/></h4>
                                <div class="dropdown">
                                    <a class="btn btn-outline-secondary dropdown-toggle" id="projectSettingsDropdownMenuButton" data-bs-toggle="dropdown" href="#">
                                        <i class="bi bi-gear-fill" aria-hidden="true"></i>&nbsp;Actions
                                    </a>
                                    <ul class="dropdown-menu" aria-labelledby="projectSettingsDropdownMenuButton">
                                        <li>
                                            <g:if test="${projectInstance.archived}">
                                                <span class="expedition disabled" title="You cannot activate an archived expedition."><i class="bi bi-toggle-off icon-fw" aria-hidden="true"></i> Activate expedition</span>
                                            </g:if>
                                            <g:else>
                                            <a id="btnToggleActivation" class="dropdown-item" href="#">
                                                <i id="project-active-toggle-icon" class="bi ${projectInstance.inactive ? 'bi-toggle-on' : 'bi-toggle-off'} icon-fw" aria-hidden="true"></i> ${projectInstance.inactive ? 'Activate expedition' : 'Deactivate expedition'}
                                            </a>
                                            </g:else>
                                        </li>
                                        <li class="dropdown-divider"></li>
                                        <li>
                                            <g:link controller="task" action="projectAdmin" id="${projectInstance.id}" class="dropdown-item"><i class="bi bi-share-fill icon-fw" aria-hidden="true"></i>&nbsp;Expedition administration</g:link>
                                        </li>
                                        <li>
                                            <g:link controller="project" action="index" id="${projectInstance.id}" class="dropdown-item"><i class="bi bi-house-fill icon-fw" aria-hidden="true"></i>&nbsp;Expedition home page</g:link>
                                        </li>
                                        <li class="dropdown-divider"></li>
                                        <li>
                                            <g:link controller="institutionMessage" action="create" params="${[projectId: projectInstance.id]}" class="dropdown-item">
                                                <i class="bi bi-envelope icon-fw" aria-hidden="true"></i>&nbsp;Send a message to Volunteers
                                            </g:link>
                                        </li>
                                        <li class="dropdown-divider"></li>
                                        <li>
                                            <a id="btnDeleteProject" href="#" class="dropdown-item alert-danger"><i class="bi bi-x-lg icon-fw" aria-hidden="true"></i>&nbsp;Delete expedition</a>
                                        </li>
                                    </ul>
                                </div>

                        </div>
                        <div class="card-body">
                            <g:layoutBody/>
                        </div>
                        <g:ifPageProperty name="page.pageFooter">
                            <div class="card-footer bg-light d-flex justify-content-start py-3 g-2">
                                <g:pageProperty name="page.pageFooter"/>
                            </div>
                        </g:ifPageProperty>
                        <g:ifPageProperty name="page.pageFooterDanger">
                            <div class="card-footer bg-danger-subtle border-top border-danger-subtle d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-2 py-3">
                                <g:pageProperty name="page.pageFooterDanger"/>
                            </div>
                        </g:ifPageProperty>

                        <g:form name="activationForm" controller="project" action="update" class="d-none activation-form">
                            <g:hiddenField name="id" value="${projectInstance.id}"/>
                            <g:if test="${projectInstance.inactive}">
                                <g:hiddenField name="inactive" value="false"/>
                            </g:if>
                            <g:else>
                                <g:hiddenField name="inactive" value="true"/>
                            </g:else>
                        </g:form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<asset:javascript src="tinymce-simple" asset-defer="" />
<asset:script type="text/javascript">
    $(document).ready(function () {
        $("#btnDeleteProject").click(function (e) {
            e.preventDefault();
            var opts = {
                title: "Delete expedition '${projectInstance.name.encodeAsJavaScript()}'",
                url: "${createLink(action:"deleteProjectFragment",id: projectInstance.id)}"
            };

            bvp.showModal(opts);
        });

        $("#btnToggleActivation").click(function (e) {
            e.preventDefault();
            $("#activationForm").submit();
        });

    });
</asset:script>
</body>
</g:applyLayout>