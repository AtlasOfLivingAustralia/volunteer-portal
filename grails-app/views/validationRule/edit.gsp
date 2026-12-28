<%@ page import="au.org.ala.volunteer.TemplateField" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="validation-rules">
    <g:set var="entityName" value="${message(code: 'validationRule.label', default: 'Validation Rule')}"/>
    <g:set var="pageAction" value="${isNew ? 'create' : 'edit'}"/>
    <title><cl:pageTitle title="${message(code: 'default.' + pageAction + '.label', args: [entityName])}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.' + pageAction + '.label', args: [entityName])} - ${rule.name}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'validationRule', action: 'list'), label: message(code: 'default.validationRuleList.label', default: 'Manage Validation Rules')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.' + pageAction + '.label', args: [entityName])} - ${rule.name}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<cl:globalErrors bean="${rule}"/>

<div id="edit-validation-rule">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Edit the validation rule's pattern, test behavior, and messages below.</p>
            </div>
        </div>
    </div>

    <g:form method="post">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} details</h2>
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
        </section>
        <div class="d-flex align-items-center gap-2 mt-4">
            <g:if test="${isNew}">
                <g:actionSubmit class="btn save btn-primary px-4" action="update" value="${message(code: 'default.button.create.label', default: 'Create')}"/>
            </g:if>
            <g:if test="${!isNew}">
                <g:actionSubmit class="btn save btn-primary px-4" action="update" value="${message(code: 'default.button.update.label', default: 'Update')}"/>
            </g:if>
            <a href="${createLink(controller: 'validationRule', action: 'list')}" class="btn btn-outline-secondary">Cancel</a>
        </div>
        </g:form>
</div>
</body>
</html>
