<%@ page import="au.org.ala.volunteer.AchievementDescription" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-achievementSettings">
    <g:set var="entityName" value="${message(code: 'achievementDescription.label', default: 'Badge Description')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
    <asset:stylesheet src="label-autocomplete.css"/>
</head>

<body>
<content tag="pageTitle">Tester</content>

<content tag="adminButtonBar">
    %{--This is just for formatting purposes--}%
    <div style="height: 40px;">&nbsp;</div>
</content>

<div id="edit-achievementDescription" class="content scaffold-edit" role="main">

    <div class="row">
        <g:form action="editTest" id="${achievementDescriptionInstance?.id}" method="GET">

            <h5 class="mb-3">Check User</h5>
            <label class="form-label fw-semibold" for="user">
                <g:message code="user.label" default="User"/>
                <asset:image src="spinner.gif" height="16px" width="16px" id="ajax-spinner"
                             class="d-none"/>
            </label>
            <div class="input-group mb-3">
                <input id="user" class="form-control" type="text" value="${displayName}" autocomplete="off"/>
                <input type="submit" class="save btn btn-secondary" id="testButton"
                       value="${message(code: 'default.button.test.label', default: 'Test')}"/>
            </div>
            <input id="userId" name="userId" type="hidden" value="${userId}"/>
        </g:form>
    </div>

    <cl:hr/>

    <div class="row table-responsive">
        <h5 class="mb-3">Test Results</h5>
        <table class="table">
            <thead>
            <tr>
                <th>User</th>
                <th>Achieved?</th>
            </tr>
            </thead>
            <tbody>
            <g:each in="${cheevMap}" var="cheev">
                <tr>
                    <td>
                        ${cheev.key}
                    </td>
                    <td>
                        ${cheev.value}
                    </td>
                </tr>
            </g:each>
            </tbody>
        </table>
    </div>

</div>
<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script>
    $(function($) {
        var url = "${createLink(controller: 'leaderBoardAdmin', action: 'findEligibleUsers')}";


        labelAutocomplete("#user", url, '#ajax-spinner', function(item) {
            $('#userId').val(item.userId);
            $('#testButton').click();
            return null;
        }, 'displayName');
    });
</asset:script>
</body>
</html>
