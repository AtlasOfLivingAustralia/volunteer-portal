<%@ page import="au.org.ala.volunteer.User" %>
<%@ page import="au.org.ala.volunteer.LabelColour" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="users">
    <g:set var="entityName" value="${message(code: 'user.label', default: 'User')}"/>
    <title><cl:pageTitle title="${message(code: 'default.edit.label', args: [entityName])}"/></title>
    <link href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.bootstrap5.min.css">
</head>

<body>
<cl:adminHeaderContent title="Edit User" hideTitle="true">
    <%
        pageScope.crumbs = [
            [link: createLink(controller: 'user', action: 'adminList'), label: message(code: 'default.users.admin.label', default: 'Manage Users')]
        ]
    %>

    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.edit.label', args: [entityName])}</h1>
        </div>
    </div>
</cl:adminHeaderContent>

<cl:globalErrors bean="${userInstance}"/>

<div class="row g-4">
    <div class="col-xl-8">
        <g:form method="post">
            <g:hiddenField name="id" value="${userInstance?.id}"/>
            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">${entityName} Details</h2>
                <div class="card-body">
                    <p class="small text-body-secondary">Edit the following details for this ${entityName}. These details are synchronised from the authorisation service.</p>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label for="displayName" class="form-label fw-bold"><g:message code="user.displayName.label" default="Name"/></label>
                            <g:textField name="displayName" class="form-control" disabled="disabled"
                                         value="${fieldValue(bean: userInstance, field: 'displayName')}"/>
                        </div>
                        <div class="col-md-6">
                            <label for="userId" class="form-label fw-bold"><g:message code="user.userId.label" default="User Id"/></label>
                            <g:textField name="userId" class="form-control ${hasErrors(bean: userInstance, field: 'userId', 'is-invalid')}" disabled="disabled"
                                         value="${fieldValue(bean: userInstance, field: 'userId')}"/>
                            <cl:fieldError bean="${userInstance}" field="userId"/>
                        </div>
                        <div class="col-md-6">
                            <label for="transcribedCount" class="form-label fw-bold"><g:message code="user.transcribedCount.label" default="Transcribed Count"/></label>
                            <g:textField name="transcribedCount" class="form-control ${hasErrors(bean: userInstance, field: 'transcribedCount', 'is-invalid')}"
                                         value="${fieldValue(bean: userInstance, field: 'transcribedCount')}"/>
                            <cl:fieldError bean="${userInstance}" field="transcribedCount"/>
                        </div>
                        <div class="col-md-6">
                            <label for="validatedCount" class="form-label fw-bold"><g:message code="user.validatedCount.label" default="Validated Count"/></label>
                            <g:textField name="validatedCount" class="form-control ${hasErrors(bean: userInstance, field: 'validatedCount', 'is-invalid')}"
                                         value="${fieldValue(bean: userInstance, field: 'validatedCount')}"/>
                            <cl:fieldError bean="${userInstance}" field="validatedCount"/>
                        </div>
                        <div class="col-12">
                            <label for="email" class="form-label fw-bold"><g:message code="user.email.label" default="Email Address"/></label>
%{--                            <g:textField name="email" class="form-control ${hasErrors(bean: userInstance, field: 'email', 'is-invalid')}"--}%
%{--                                         value="${fieldValue(bean: userInstance, field: 'email')}"/>--}%
                            <div class="input-group">
                                <input type="password" class="form-control ${hasErrors(bean: userInstance, field: 'email', 'is-invalid')}"
                                       name="email" id="email" value="${fieldValue(bean: userInstance, field: 'email')}" autocomplete="off" />
                                <button class="btn btn-outline-secondary" type="button" id="toggleEmailBtn" aria-label="Show email address">
                                    <i class="bi bi-eye" id="toggleEmailIcon"></i>
                                </button>
                            </div>
                            <cl:fieldError bean="${userInstance}" field="email"/>
                        </div>
                    </div>
                </div>
            </section>
            <div class="d-flex align-items-center gap-2 mt-4">
                <g:actionSubmit class="save btn btn-primary px-4" action="update"
                                value="${message(code: 'default.button.update.label', default: 'Update')}"/>
                <a href="${createLink(controller: 'user', action: 'adminList')}" class="btn btn-outline-secondary">Cancel</a>
                <button type="button" class="btn btn-secondary ms-auto" id="recalculate-scores">Recalculate scores</button>
                <g:actionSubmit class="delete btn btn-danger" action="delete"
                                value="${message(code: 'default.button.delete.label', default: 'Delete')}"/>
            </div>
        </g:form>
        <g:form action="recalculateScores" method="post" name="recalculate-scores-form">
            <g:hiddenField name="id" id="recalculate-scores-user-id" value="${userInstance?.id}"/>
        </g:form>
    </div>

    <div class="col-xl-4 d-flex flex-column gap-4">
        <section class="card shadow-sm">
            <h2 class="card-header bg-light fs-6 fw-bold mb-0">${entityName} Roles</h2>
            <div class="card-body">
                <p class="small text-body-secondary">Roles control access to different parts of the system. Manage assigned roles using the button below.</p>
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
                <a class="btn btn-outline-secondary"
                   href="${createLink(controller: 'admin', action: 'manageUserRoles', params: [userid: userInstance.id])}"
                   title="Edit User Roles">
                    <i class="bi bi-people-fill" aria-hidden="true"></i> Edit user roles
                </a>
            </div>
        </section>

        <section class="card shadow-sm">
            <h2 class="card-header bg-light fs-6 fw-bold mb-0">${entityName} Tags</h2>
            <g:form method="post">
                <div class="card-body">
                    <g:hiddenField name="id" id="add-label-user-id" value="${userInstance?.id}"/>
                    <label for="tag-select" class="form-label fw-bold"><g:message code="user.labels.label" default="Tags"/></label>
                    <div class="input-group">
                        <g:select name="tag" from="${userLabelList}" optionKey="id" class="form-select"
                                  noSelection="['': '- Select a Tag -']"
                                  optionValue="value" data-live-search="true" id="tag-select"/>
                        <g:actionSubmit class="save btn btn-secondary" action="addUserLabel"
                                        value="${message(code: 'default.button.save.label', default: 'Add Tag')}"/>
                    </div>
                    <div id="labels" class="d-flex flex-wrap gap-2 mt-3">
                        <g:each in="${userInstance.labels}" var="l">
                            <g:set var="labelClassName" value="${l.category.labelColour ?: 'base'}"/>
                            <web:badge badge="${labelClassName}">${l.value} <i
                                    class="bi bi-x-circle-fill pointer delete-label" data-label-id="${l.id}" aria-hidden="true"></i>
                            </web:badge>
                        </g:each>
                    </div>
                </div>
            </g:form>
        </section>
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

    $('#recalculate-scores').click(function() {
        bvp.confirm('Recalculate scores? Any unsaved edits on this page will be discarded.', function() {
            $('#recalculate-scores-form')[0].submit();
        });
    });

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

    $('#toggleEmailBtn').click(function() {
        const emailInput = $('#email');
        const emailIcon = $('#toggleEmailIcon');
        const isPasswordType = emailInput.attr('type') === 'password';

        emailInput.attr('type', isPasswordType ? 'text' : 'password');
        emailIcon.toggleClass('bi-eye bi-eye-slash');
    });
});
</asset:script>
</body>
</html>
