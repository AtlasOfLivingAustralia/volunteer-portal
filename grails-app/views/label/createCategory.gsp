<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'default.label.category.label', default: 'Category')}"/>
    <title><g:message code="default.create.label" args="[entityName]" default="Create"/></title>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.create.label', args: [entityName], default: 'Create')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
            [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
            [link: createLink(controller: 'label'), label: message(code: 'default.label.admin', default: 'Manage Tags')]
        ]
    %>
</cl:headerContent>

<g:hasErrors bean="${labelCategory}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: labelCategory, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Label Category could not be updated', args: [entityName, labelCategory?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Label Category. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="create-project" class="container">

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark"><g:message code="default.label.category.label" default="${entityName}"/> Details</h4>
            <p class="card-subtitle text-muted small mb-0">Fill out the following details for your <g:message code="default.label.category.label" default="${entityName}"/>. </p>
        </div>

        <g:form action="saveCategory">
            <div class="card-body">
                <div class="mb-3 form-group required">
                    <label class="form-label fw-semibold" for="categoryName"><g:message code="default.label.category.label" default="${entityName}"/> Name</label>
                    <g:textField class="form-control" id="categoryName" name="name" value="${params?.name}" required="required"/>
                </div>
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