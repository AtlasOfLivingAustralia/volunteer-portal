<%@ page import="au.org.ala.volunteer.TemplateField" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'validationRule.label', default: 'ValidationRule')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
</head>

<body class="admin">

<g:hasErrors bean="${rule}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: rule, style: 'danger',
                      alertTitle: message(code: 'default.not.updated.message', default: 'ValidationRule could not be updated', args: [entityName, rule?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your ValidationRule. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div class="container">
    <cl:headerContent title="${message(code: 'default.edit.label', args: [entityName])} - ${rule.name}" selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                    [link: createLink(controller: 'validationRule', action: 'list'), label: message(code: 'default.list.label', args: ['ValidationRule'])],
            ]
        %>
    </cl:headerContent>
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Details</h4>
            <p class="card-subtitle text-muted small mb-0">
                Edit the following details for your ${entityName}.
            </p>
        </div>
        <g:form method="post">
            <div class="card-body">
                <g:hiddenField name="id" value="${rule?.id}"/>
                <g:hiddenField name="version" value="${rule?.version}"/>

                <div class="mb-3">
                    <label for="name" class="form-label fw-semibold"><g:message code="validationRule.name.label" default="Name"/></label>
                    <g:textField name="name" class="form-control ${hasErrors(bean: rule, field: 'name', 'is-invalid')}" value="${rule?.name}"/>
                    <cl:fieldError bean="${rule}" field="name"/>
                </div>

                <div class="mb-3">
                    <label for="description" class="form-label fw-semibold"><g:message code="validationRule.description.label" default="Description"/></label>
                    <g:textField name="description" class="form-control ${hasErrors(bean: rule, field: 'description', 'is-invalid')}" value="${rule?.description}"/>
                    <cl:fieldError bean="${rule}" field="description"/>
                </div>

                <div class="mb-3">
                    <label for="validationType" class="form-label fw-semibold"><g:message code="validationRule.validationType.label" default="Validation Type"/></label>
                    <g:select name="validationType" class="form-select ${hasErrors(bean: rule, field: 'validationType', 'is-invalid')}" from="${au.org.ala.volunteer.ValidationType.values()}"
                              value="${rule.validationType}"/>
                    <cl:fieldError bean="${rule}" field="validationType"/>
                </div>

                <div class="mb-3">
                    <label for="regularExpression" class="form-label fw-semibold"><g:message code="validationRule.regularExpression.label" default="Pattern"/></label>
                    <g:textField name="regularExpression" class="form-control ${hasErrors(bean: rule, field: 'regularExpression', 'is-invalid')}" value="${rule?.regularExpression}"/>
                    <cl:fieldError bean="${rule}" field="regularExpression"/>
                </div>

                <div class="form-check mb-3">
                    <g:checkBox name="testEmptyValues" class="form-check-input ${hasErrors(bean: rule, field: 'testEmptyValues', 'is-invalid')}" value="${rule?.testEmptyValues}"/>
                    <label for="testEmptyValues" class="form-label fw-semibold"><g:message code="validationRule.testEmptyValues.label" default="Test empty/blank values"/></label>
                    <cl:fieldError bean="${rule}" field="testEmptyValues"/>
                </div>

                <div class="mb-3">
                    <label for="message" class="form-label fw-semibold"><g:message code="validationRule.message.label" default="Message"/></label>
                    <g:textField name="message" class="form-control ${hasErrors(bean: rule, field: 'message', 'is-invalid')}" value="${rule?.message}"/>
                    <cl:fieldError bean="${rule}" field="message"/>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start py-3">
                <g:if test="${isNew}">
                    <g:actionSubmit class="btn save btn-primary" action="update" value="${message(code: 'default.button.create.label', default: 'Create')}"/>
                </g:if>
                <g:if test="${!isNew}">
                    <g:actionSubmit class="btn save btn-primary" action="update" value="${message(code: 'default.button.update.label', default: 'Update')}"/>
                </g:if>
                <a href="${createLink(controller: 'validationRule', action: 'list')}" class="btn btn-secondary ms-1">Cancel</a>
            </div>
        </g:form>
    </div>
</div>
</body>
</html>
