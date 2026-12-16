<%@ page import="au.org.ala.volunteer.Project" %>
<!doctype html>
<html>
<head>
    <meta name="layout" content="digivol-projectSettings"/>
</head>

<body>

<content tag="pageTitle">Picklists</content>

<content tag="adminButtonBar">
</content>

<g:form method="post">
    <g:hiddenField name="id" value="${projectInstance?.id}"/>
    <g:hiddenField name="version" value="${projectInstance?.version}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_PICKLIST}" />

    <g:if test="${!savedCollectionCode}">
        <div class="alert alert-warning">
            A picklist with a specific 'Collection Code' must be
            <a href="${createLink(controller: 'picklist', action: 'manage')}">loaded</a> first to enable the picklist functionality for this expedition.
        </div>
    </g:if>

    <div class="mb-3">
        <div class="d-flex justify-content-between g-1">
            <label class="form-label fw-semibold" for="picklistInstitutionCode">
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
        <div class="mb-3">
            <div class="fw-semibold mb-2">Available picklists for ${savedCollectionCode}</div>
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

    <div class="form-group">
        <div class="col-md-offset-3 col-md-9">
            <g:actionSubmit class="save btn btn-primary" action="updatePicklistSettings"
                            value="${message(code: 'default.button.update.label', default: 'Update')}"/>
        </div>
    </div>

</g:form>
</body>
</html>
