<%@ page import="org.springframework.validation.FieldError; au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-institutionSettings"/>
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
    <asset:stylesheet src="bootstrap-colorpicker"/>
</head>

<body>
    <content tag="pageTitle">General Settings</content>
    <content tag="adminButtonBar">
        <g:if test="${institutionInstance?.isApproved}">
            <a class="btn btn-sm btn-outline-secondary" href="${createLink(controller: 'institution', action: 'index', id: institutionInstance.id)}">
                <i class="fa fa-eye"></i> View client page
            </a>
        </g:if>
    </content>

    <g:hasErrors bean="${institutionInstance}">
        <g:render template="/common/notificationAlert"
                  model="[attachedBean: institutionInstance, style: 'danger', initiallyVisible: true,
                          alertTitle: message(code: 'default.not.updated.message', default: 'Institution could not be updated', args: [entityName, institutionInstance?.name]),
                          alertDescription: message(code: 'default.alert.description.error',
                                  default: 'There were errors with saving your Institution. Please review the errors below and try again.', args: [entityName])]"/>
    </g:hasErrors>

    <div id="edit-institution" class="content scaffold-edit" role="main">

        <g:form controller="institutionAdmin" action="update" id="${institutionInstance?.id}" name="editInstitutionForm" method="PUT">
            <g:hiddenField name="version" value="${institutionInstance?.version}"/>

            <g:render template="form" model="[mode: 'edit']"/>

            <div class="mb-3">

                <g:if test="${!institutionInstance?.isApproved && !institutionInstance.createdBy}">
                    <blockquote class="small">
                        <i class="fa fa-info me-2"></i>This institution's contact/admin does not have an ALA account. You will be assigned
                        Institution Admin when approving this institution.
                    </blockquote>
                </g:if>
            </div>

            <content tag="pageFooter">
                <g:submitButton class="save btn btn-primary" name="update" onclick="document.editInstitutionForm.submit();"
                                value="${message(code: 'default.button.update.label', default: 'Update')}"/>
                <g:if test="${!institutionInstance?.isApproved}">
                    <g:actionSubmit class="save btn btn-success ms-2" name="approve"
                                    value="${message(code: 'default.button.approve.label', default: 'Approve')}"/>
                </g:if>
            </content>
        </g:form>
    </div>
</body>
</html>
