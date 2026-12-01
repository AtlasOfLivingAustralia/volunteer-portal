<%@ page import="au.org.ala.volunteer.User" %>
<%@ page import="au.org.ala.volunteer.LabelColour" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'user.label', default: 'User')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
    <link href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.bootstrap5.min.css">
</head>

<body class="admin">

<cl:headerContent crumbLabel="Edit User"
                  title="Edit User" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
            [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
            [link: createLink(controller: 'user', action: 'adminList'), label: message(code: 'default.users.admin.label', default: 'Manage Users')]
        ]
    %>
</cl:headerContent>

<g:hasErrors bean="${userInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: userInstance, style: 'danger',
                      alertTitle: message(code: 'default.not.updated.message', default: 'User could not be updated', args: [entityName, userInstance?.displayName]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving this User. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div class="container">
    <g:form method="post">

        <div class="card shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Details</h4>
                <p class="card-subtitle text-muted small mb-0">
                    Edit the following details for this ${entityName}. Note, these details are synchronised from the authorisation service.
                </p>
            </div>

            <div class="card-body">
                <div class="row">
                    <g:hiddenField name="id" value="${userInstance?.id}"/>

                    <div class="mb-3">
                        <label for="displayName" class="form-label fw-semibold"><g:message code="user.displayName.label" default="Name"/></label>
                        <g:textField name="displayName" class="form-control" disabled="disabled"
                                     value="${fieldValue(bean: userInstance, field: 'displayName')}"/>
                    </div>

                    <div class="mb-3">
                        <label for="transcribedCount" class="form-label fw-semibold">
                            <g:message code="user.transcribedCount.label" default="Transcribed Count"/>
                        </label>
                        <g:textField name="transcribedCount" class="form-control ${hasErrors(bean: userInstance, field: 'transcribedCount', 'is-invalid')}"
                                     value="${fieldValue(bean: userInstance, field: 'transcribedCount')}"/>
                        <cl:fieldError bean="${userInstance}" field="transcribedCount"/>
                    </div>

                    <div class="mb-3">
                        <label for="validatedCount" class="form-label fw-semibold">
                            <g:message code="user.validatedCount.label" default="Validated Count"/>
                        </label>
                        <g:textField name="validatedCount" class="form-control ${hasErrors(bean: userInstance, field: 'validatedCount', 'is-invalid')}"
                                     value="${fieldValue(bean: userInstance, field: 'validatedCount')}"/>
                        <cl:fieldError bean="${userInstance}" field="validatedCount"/>
                    </div>

                    <div class="mb-3">
                        <label for="userId" class="form-label fw-semibold">
                            <g:message code="user.userId.label" default="User Id"/>
                        </label>
                        <g:textField name="userId" class="form-control ${hasErrors(bean: userInstance, field: 'userId', 'is-invalid')}" disabled="disabled"
                                     value="${fieldValue(bean: userInstance, field: 'userId')}"/>
                        <cl:fieldError bean="${userInstance}" field="userId"/>
                    </div>

                    <div class="mb-3">
                        <label for="email" class="form-label fw-semibold">
                            <g:message code="user.email.label" default="Email Address"/>
                        </label>
                        <g:textField name="email" class="form-control ${hasErrors(bean: userInstance, field: 'email', 'is-invalid')}"
                                     value="${fieldValue(bean: userInstance, field: 'email')}"/>
                        <cl:fieldError bean="${userInstance}" field="email"/>
                    </div>

                </div>

            </div>

            <!-- Card Actions -->
            <div class="card-footer bg-light d-flex justify-content-start gap-2 py-3">
            <g:actionSubmit class="save btn btn-primary" action="update"
                            value="${message(code: 'default.button.update.label', default: 'Update')}"/>

            <a href="${createLink(controller: 'user', action: 'adminList')}" class="btn btn-secondary">Cancel</a>

            <g:actionSubmit class="delete btn btn-danger" action="delete"
                            value="${message(code: 'default.button.delete.label', default: 'Delete')}"/>
            </div>
        </div>
    </g:form>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Roles</h4>
            <p class="card-subtitle text-muted small mb-0">
                Roles assigned to this user. Roles are used to control access to different parts of the system. You can edit the roles assigned to this user by clicking the "Edit user roles" button below.
            </p>
        </div>

        <div class="card-body">
            <ul class="list-group list-group-flush mb-3">
                <g:each in="${roles}" var="roleInfo">
                    <li class="list-group-item d-flex justify-content-between align-items-center">
                        ${roleInfo.role}
                        <web:badge class="bg-secondary">
                            ${roleInfo.scope ?: message(code: 'user.role.site-wide.label', default: 'Site-wide')}
                        </web:badge>
                    </li>
                </g:each>

                <g:if test="${roles.isEmpty()}">
                    <li class="list-group-item">
                        <g:message code="user.roles.none.label" default="No roles assigned"/>
                    </li>
                </g:if>
            </ul>

            <a class="btn btn-sm btn-outline-secondary"
               href="${createLink(controller: 'admin', action: 'manageUserRoles', params: [userid: userInstance.id])}"
               title="Edit User Roles">
                <i class="fa fa-users"></i> Edit user roles
            </a>
        </div>
    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Tags</h4>
            <p class="card-subtitle text-muted small mb-0">
                Tags assigned to this user. Tags are used to categorize and organize users within the system.
            </p>
        </div>

        <g:form method="post">
        <div class="card-body">
            <g:hiddenField name="id" id="add-label-user-id" value="${userInstance?.id}"/>
            <div class="row">
                <div class="mb-3">
                    <label for="label" class="form-label fw-semibold"><g:message code="user.labels.label" default="Tags"/></label>
                    <div class="input-group">
                        <g:select name="tag" from="${userLabelList}" optionKey="id" class="form-select"
                                  noSelection="['': '- Select a Tag -']"
                                  optionValue="value" data-live-search="true" id="tag-select"/>
                        <g:actionSubmit class="save btn btn-outline-secondary" action="addUserLabel"
                                        value="${message(code: 'default.button.save.label', default: 'Add Tag')}"/>
                    </div>

                    <div id="labels" class="mt-2">
                        <g:each in="${userInstance.labels}" var="l">
                            <g:set var="labelClassName" value="${l.category.labelColour ?: 'base'}"/>
                            <web:badge badge="${labelClassName}">${l.value} <i
                                    class="fa fa-times-circle pointer delete-label" data-label-id="${l.id}"></i>
                            </web:badge>
                        </g:each>
                    </div>
                </div>
            </div>
        </div>
        </g:form>
    </div>

</div>


<asset:javascript src="bvp-select.js" asset-defer="" />
<script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>
<asset:script type="text/javascript" asset-defer="">
$(function() {
    function projectSelectOptions() {
        const base = {
            create: false,
            persist: false,
            allowEmptyOption: true,
            searchField: ['text'],
            placeholder: 'Select a tag...'
        };

        return base;
    }

    bvpSelect.init('#tag-select', projectSelectOptions());

    function onDeleteLabelClick (e) {
        e.preventDefault();
        var userId = $('#add-label-user-id').val();
        var labelIdToRemove = e.target.dataset.labelId

        $.ajax({
            type: 'POST',
            dataType: 'json',
            cache: false,
            url: '${createLink(controller: "user", action: "deleteLabel")}?selectedLabelId=' + labelIdToRemove + '&userId=' + userId,
            success: function (data) {
                var t = $(e.target);
                var p = t.parent("span");
                p.remove();
            },  error: function (jqXHR, textStatus, errorThrown) {
                console.log('user/deleteLabel: Error - ' + errorThrown);
            }
        });
    }

    $('#labels').on('click', 'i.delete-label', onDeleteLabelClick);

    let deleteConfirmed = false;
    $('.delete').click(function(e) {
        if (deleteConfirmed) {
            return true;
        }
        e.preventDefault();
        const self = this;
        bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: [entityName])}', function() {
            deleteConfirmed = true;
            $(self).click();
        });
    });
});
</asset:script>
</body>
</html>
