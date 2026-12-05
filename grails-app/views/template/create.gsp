<%@ page import="au.org.ala.volunteer.Template" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'template.label', default: 'Template')}"/>
    <title><g:message code="default.create.label" args="[entityName]"/></title>
</head>

<body class="admin">
<div class="container">
    <cl:headerContent title="${message(code: 'default.create.label', args: [entityName])}" selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                    [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: "Manage Templates")]
            ]
        %>
    </cl:headerContent>

    <g:hasErrors bean="${templateInstance}">
        <g:render template="/common/notificationAlert"
                  model="[attachedBean: templateInstance, style: 'danger', initiallyVisible: true,
                          alertTitle: message(code: 'default.not.updated.message', default: 'Template could not be updated', args: [entityName, templateInstance?.name]),
                          alertDescription: message(code: 'default.alert.description.error',
                                  default: 'There were errors with saving your Template. Please review the errors below and try again.', args: [entityName])]"/>
    </g:hasErrors>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Template Details</h4>
            <p class="card-subtitle text-muted small mb-0">Fill out the following details for your Template. </p>
        </div>
        <g:form action="save">
            <div class="card-body">
                <div class="mb-3 form-group required">
                    <label for="name" class="form-label fw-semibold"><g:message code="template.name.label" default="Name"/></label>
                    <g:textField name="name" class="form-control ${hasErrors(bean: templateInstance, field: 'name', 'is-invalid')}" maxlength="200" required="required" value="${templateInstance?.name}"/>
                    <cl:fieldError bean="${templateInstance}" field="name"/>
                </div>

                <div class="mb-3">
                    <label for="viewName" class="form-label fw-semibold"><g:message code="template.viewName.label" default="View Name"/></label>
                    <g:if test="${availableViews}">
                        <g:select from="${availableViews}" name="viewName" class="form-select ${hasErrors(bean: templateInstance, field: 'viewName', 'is-invalid')}"
                                  value="${templateInstance?.viewName}"/>
                    </g:if>
                    <g:else>
                        <g:textField name="viewName" class="form-control ${hasErrors(bean: templateInstance, field: 'viewName', 'is-invalid')}" value="${templateInstance?.viewName}"/>
                    </g:else>
                    <cl:fieldError bean="${templateInstance}" field="viewName"/>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start py-3">
                <g:submitButton name="create" class="btn btn-primary"
                                value="${message(code: 'default.button.create.label', default: 'Create')}"/>
            </div>
        </g:form>
    </div>
</div>
</body>
</html>
