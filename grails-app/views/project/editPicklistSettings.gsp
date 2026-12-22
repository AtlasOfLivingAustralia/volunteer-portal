<%@ page import="au.org.ala.volunteer.Project" %>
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

<g:form method="post">
    <g:hiddenField name="id" value="${projectInstance?.id}"/>
    <g:hiddenField name="version" value="${projectInstance?.version}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_PICKLIST}"/>

    <section class="card shadow-sm">
        <h2 class="card-header bg-light fs-6 fw-bold mb-0">Picklists</h2>
        <div class="card-body">
            <g:if test="${!savedCollectionCode}">
                <div class="alert alert-warning">
                    A picklist with a specific 'Collection Code' must be
                    <a href="${createLink(controller: 'picklist', action: 'manage')}">loaded</a> first to enable the picklist functionality for this expedition.
                </div>
            </g:if>

            <div class="mb-3">
                <div class="d-flex justify-content-between g-1">
                    <label class="form-label fw-bold" for="picklistInstitutionCode">
                        <g:message code="project.picklistInstitutionCode.label" default="Picklist Collection Code"/>
                    </label>
                    <a href="${createLink(controller: 'picklist', action: 'manage')}" class="btn btn-link btn-sm p-0 text-decoration-none text-end">
                        <g:message code="project.picklist.manage.link" default="Manage Picklists"/>
                    </a>
                </div>

                <g:select class="form-select" name="picklistInstitutionCode" from="${picklistInstitutionCodes}" noSelection="['':'- Select a Collection Code -']"
                          value="${projectInstance?.picklistInstitutionCode}"/>

                <blockquote class="text-muted small">
                    <i class="bi bi-info-lg me-2" aria-hidden="true"></i> A picklist is a list of items a volunteer can select from when transcribing tasks. You can have a picklist for specified DwC fields or fields with classifiers.
                </blockquote>
            </div>

            <g:if test="${savedCollectionCode}">
                <div>
                    <div class="fw-bold mb-2">Available picklists for ${savedCollectionCode}</div>
                    <ul class="list-group">
                        <g:if test="${availablePicklists}">
                            <g:each in="${availablePicklists}" var="picklist">
                                <li class="list-group-item">${picklist.uiLabel}</li>
                            </g:each>
                        </g:if>
                        <g:else><li class="list-group-item">No picklists are available for this collection code.</li></g:else>
                    </ul>
                </div>
            </g:if>
        </div>
    </section>

    <div class="d-flex align-items-center gap-3 mt-4">
        <g:actionSubmit class="btn btn-primary px-4" action="updatePicklistSettings"
                        value="${message(code: 'default.button.update.label', default: 'Update')}"/>
    </div>
</g:form>
</body>
</html>
