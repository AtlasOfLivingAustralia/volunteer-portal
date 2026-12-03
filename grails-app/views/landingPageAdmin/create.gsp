<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="landingPageAdmin.label" default="Landing Page Configuration"/></title>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'create.landingPage.label', default: 'Create Landing Page')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'landingPageAdmin', action: 'index'), label: message(code: 'default.landingPageAdmin.label', default: 'Manage Landing Pages')]
        ]
    %>
</cl:headerContent>

<g:hasErrors bean="${landingPageInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: landingPageInstance, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Landing Page could not be updated', args: [entityName, landingPageInstance?.title]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Landing Page. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

    <div class="container">

        <div class="card shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h4 class="card-title mb-1 fw-bold text-dark">Landing Page Details</h4>
                <p class="card-subtitle text-muted small mb-0">Fill out the following details for your Landing Page. </p>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-12">
                        <g:render template="generalForm"/>
                    </div>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start py-3">
                <g:submitButton class="save btn btn-primary" name="save" onclick="document.getElementById('generalForm').submit();" value="${message(code: 'default.button.save.label', default: 'Save')}"/>
            </div>
        </div>
    </div>
</body>
</html>
