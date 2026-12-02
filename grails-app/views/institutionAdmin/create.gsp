<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <g:set var="entry" value="CREATE"/>
    <title><g:message code="default.create.label" args="[entityName]"/></title>
    <asset:stylesheet src="bootstrap-colorpicker"/>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.create.label', args: [entityName])}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'institutionAdmin'), label: message(code: 'default.institutions.label', default: 'Manage Institutions')]
        ]
    %>
</cl:headerContent>

<g:hasErrors bean="${institutionInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: institutionInstance, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Institution could not be updated', args: [entityName, institutionInstance?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Institution. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="create-institution" class="container">

    <div class="card shadow mb-3">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Institution Details</h4>
            <p class="card-subtitle text-muted small mb-0">Fill out the following details for your Institution. </p>
        </div>

        <g:form name="createInstitutionForm" action="save">
            <div class="card-body">
                <input type="hidden" name="isApproved" value="true" />
                <g:render template="form"/>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start py-3">
                <g:submitButton name="create" class="save btn btn-primary"
                                value="${message(code: 'default.button.create.label', default: 'Create')}"/>
            </div>
        </g:form>
    </div>
</div>
</body>
</html>
