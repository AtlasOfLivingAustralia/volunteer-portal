<%@ page import="au.org.ala.volunteer.AchievementDescription" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-achievementSettings">
    <g:set var="entityName" value="${message(code: 'achievementDescription.label', default: 'Badge Description')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
    <asset:stylesheet href="codemirror/codemirror-monokai.css" />
</head>

<body>
<content tag="pageTitle">General Settings</content>

<content tag="adminButtonBar">

    <form class="d-inline-block">
        <div class="form-check form-switch form-switch-lg">
            <label class="form-check-label" id="switchLgLabel" for="switchLg">${achievementDescriptionInstance?.enabled ? 'Enabled' : 'Disabled'}</label>
            <input class="form-check-input" type="checkbox" name="enabled" role="switch" id="switchLg" ${achievementDescriptionInstance?.enabled ? 'checked="checked"' : ''}>
        </div>
    </form>
</content>

<g:hasErrors bean="${achievementDescriptionInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: achievementDescriptionInstance, style: 'danger',
                      alertTitle: message(code: 'default.not.updated.message', default: 'Achievement could not be updated', args: [entityName, achievementDescriptionInstance?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Achievement. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="edit-achievementDescription" class="content scaffold-edit" role="main">
    <g:form url="[resource: achievementDescriptionInstance, action: 'update']" name="achievementEditForm" method="PUT">
        <g:hiddenField name="version" value="${achievementDescriptionInstance?.version}"/>

        <g:render template="form"/>
    </g:form>
    <g:form class="d-none delete-form" action="delete"
            id="${achievementDescriptionInstance?.id}" method="delete">
    </g:form>
    <content tag="pageFooter">
        <g:actionSubmit class="save btn btn-primary" action="update"
                        value="${message(code: 'default.button.update.label', default: 'Update')}"/>
        <button type="button" class="btn btn-danger ms-2" id="deleteButton">Delete</button>
    </content>
</div>

<asset:javascript src="codemirror/codemirror-groovy-js-sublime.js" asset-defer="" />
<asset:script type="text/javascript" asset-defer="">
    $(function() {

        $('#deleteButton').on('click', function(e) {
            e.preventDefault();
            bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: [entityName])}', function() {
                $('form.delete-form').submit();
            });
        });

        $(document).on('change', "[name='enabled']", function (event) {
            // Get checkbox state
            const state = $(event.target).prop('checked');
            let p = $.ajax({
                type: 'POST',
                headers: {
                    Accept : "application/json"
                },
                url: '${createLink(controller: 'achievementDescription', action: 'enable', id: achievementDescriptionInstance?.id)}?format=json',
                data: {
                    enabled: state
                },
                dataType: 'json'
            });

            p.success(function (data, textStatus, jqXHR) {
                $('#switchLgLabel').text(state ? 'Enabled' : 'Disabled');
            });

            p.fail(function ( jqXHR, textStatus, errorThrown ) {
                bvp.alert("Could not enable badge. Please refresh and try again. If the problem persists, please contact the system administrator.");
                console.log(errorThrown);
            });
        });
    });

</asset:script>
</body>
</html>
