<%@ page import="org.springframework.validation.FieldError" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'tutorial.name.label', default: 'Tutorial')}"/>
    <title><g:message code="default.create.label" args="[entityName]"/></title>

    <style>
        .submit-button-row {
            padding-top: 0.5rem;
        }
    </style>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.create.label', args: [entityName])}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'tutorials', action: 'manage'), label: message(code: 'tutorial.manage.label', default: 'Manage tutorials')]
        ]
    %>
</cl:headerContent>

<g:hasErrors bean="${tutorial}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: tutorial, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Tutorial could not be updated', args: [entityName, tutorial?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Tutorial. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="create-tutorial" class="container">
    <g:form action="save" enctype="multipart/form-data">
        <div class="card shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Details</h4>
                <p class="card-subtitle text-muted small mb-0">
                    Fill out the following details for your ${entityName}.
                </p>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="mb-3 <cl:ifNotSiteAdmin>form-group required</cl:ifNotSiteAdmin>">
                        <label class="form-label fw-semibold" for="institutionId">Institution</label>
                        <cl:ifSiteAdmin>
                            <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                      optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" />
                            <div class="form-text text-muted">
                                Leave institution blank for an Admin, site-wide tutorial. If an Institution is selected, the tutorial will only be available to users from that Institution.
                            </div>
                        </cl:ifSiteAdmin>
                        <cl:ifNotSiteAdmin>
                            <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                      optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" required="required" />
                        </cl:ifNotSiteAdmin>
                    </div>

                    <div class="mb-3 form-group required">
                        <label class="form-label fw-semibold" for="name">Tutorial name</label>
                        <g:textField class="form-control" maxlength="130" name="name" id="name" value="${params?.name}" required="required"/>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold" for="description">Description</label>
                        <g:textField class="form-control" name="description" maxlength="255" id="description" value="${params?.description}" />
                    </div>

                    <div class="mb-3 form-group required">
                        <label class="form-label fw-semibold" for="tutorialFile">Upload Tutorial File</label>
                        <input type="file" class="form-control" name="tutorialFile" id="tutorialFile" required="required" accept="application/pdf,.pdf"/>
                    </div>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start gap-2 py-3">
                <div class="mb-2 submit-button-row">
                    <g:submitButton name="create" class="save btn btn-primary tutorial-upload"
                                    value="${message(code: 'default.button.create.label', default: 'Save')}"/>
                </div>
            </div>
        </div>
    </g:form>
</div>
</body>
</html>