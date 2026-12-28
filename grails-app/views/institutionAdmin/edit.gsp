<%@ page import="org.springframework.validation.FieldError; au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="institutions">
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <title><cl:pageTitle title="${message(code: 'default.edit.label', args: [entityName])}"/></title>
    <asset:stylesheet src="bootstrap-colorpicker"/>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.edit.label', args: [entityName])} - ${institutionInstance.name}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'institutionAdmin'), label: message(code: 'default.institutions.label', default: 'Manage Institutions')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.edit.label', args: [entityName])} - ${institutionInstance.name}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <g:if test="${institutionInstance?.isApproved}">
                <a class="btn btn-outline-secondary" href="${createLink(controller: 'institution', action: 'index', id: institutionInstance.id)}">
                    <i class="bi bi-eye-fill me-1" aria-hidden="true"></i>View client page
                </a>
            </g:if>
        </div>
    </div>
    <g:render template="/institutionAdmin/settingsTabs"
              model="[institutionInstance: institutionInstance, activeTab: 'general']"/>
</cl:adminHeaderContent>

<cl:globalErrors bean="${institutionInstance}"/>

<div id="edit-institution">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Edit the institution's contact and public details below.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form controller="institutionAdmin" action="update" id="${institutionInstance?.id}" name="editInstitutionForm" method="PUT">
        <g:hiddenField name="version" value="${institutionInstance?.version}"/>

        <g:render template="form" model="[mode: 'edit', cards: true]"/>

        <div class="d-flex align-items-center gap-2 mt-4">
            <g:submitButton class="save btn btn-primary px-4" name="update" onclick="document.editInstitutionForm.submit();"
                            value="${message(code: 'default.button.update.label', default: 'Update')}"/>
            <g:if test="${!institutionInstance?.isApproved}">
                <g:actionSubmit class="save btn btn-success" name="approve"
                                value="${message(code: 'default.button.approve.label', default: 'Approve')}"/>
            </g:if>
        </div>
    </g:form>
</div>
</body>
</html>
