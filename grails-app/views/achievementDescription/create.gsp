<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName"
           value="${message(code: 'achievementDescription.label', default: 'Achievement Badge')}"/>
    <title><g:message code="default.create.label" args="[entityName]"/></title>
    <asset:stylesheet src="codemirror/codemirror-monokai.css" />
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'create.achievementDescription.label', default: 'Create Achievement Badge')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'achievementDescription', action: 'index'), label: message(code: 'default.achievementDescription.label', default: 'Manage Achievement Badges')]
        ]

    %>
</cl:headerContent>

<g:hasErrors bean="${achievementDescriptionInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: achievementDescriptionInstance, style: 'danger',
                      alertTitle: message(code: 'default.not.updated.message', default: 'Achievement could not be updated', args: [entityName, achievementDescriptionInstance?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Achievement. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div class="container" role="main">
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Details</h4>
            <p class="card-subtitle text-muted small mb-0">
                Fill out the following details for your ${entityName}.
            </p>
        </div>

        <g:form url="[resource: achievementDescriptionInstance, action: 'save']">
            <div class="card-body">
                <g:render template="form"/>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start gap-2 py-3">
                <g:submitButton name="create" class="save btn btn-primary"
                                value="${message(code: 'default.button.create.label', default: 'Create')}"/>
            </div>
        </g:form>
    </div>
</div>
<asset:javascript src="codemirror/codemirror-groovy-js-sublime.js" asset-defer=""/>
</body>
</html>
