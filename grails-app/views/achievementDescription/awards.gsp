<%@ page import="au.org.ala.volunteer.AchievementDescription" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-achievementSettings">
    <g:set var="entityName" value="${message(code: 'achievementDescription.label', default: 'Badge Description')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
    <asset:stylesheet src="label-autocomplete"/>
</head>

<body>
<content tag="pageTitle">Awards</content>

<content tag="adminButtonBar">
    <g:form class="d-inline-block pe-2" action="awardAll"
            id="${achievementDescriptionInstance?.id}" method="post">
        <input type="submit" class="btn btn-secondary"
               value="${message(code: 'default.button.awardAll.label', default: 'Award All Eligible')}"/>
    </g:form>
    <g:form class="d-inline-block" action="unawardAll"
            id="${achievementDescriptionInstance?.id}" method="post">
        <input type="submit" class="btn btn-danger"
               value="${message(code: 'default.button.unawardAll.label', default: 'Remove all awards')}"/>
    </g:form>
</content>

<div id="edit-achievementDescription" class="content scaffold-edit" role="main">

    <div class="row">
        <h5 class="mb-3">Grant achievement</h5>
        <g:form action="award" id="${achievementDescriptionInstance?.id}" method="POST">
            <div class="form-group">
                <label class="form-label fw-semibold" for="user">
                    <g:message code="user.label" default="User"/>
                </label>
                <div class="input-group">
                    <input class="form-control" id="user" type="text" value="${displayName}" autocomplete="off"/>
                    <input type="submit" class="save btn btn-secondary" id="awardButton"
                           value="${message(code: 'default.button.award.label', default: 'Award')}"/>
                </div>
                <input id="userId" name="userId" type="hidden" value="${userId}"/>
                <div class="col-md-3">
                    <i id="ajax-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                </div>
            </div>
        </g:form>
    </div>

    <cl:hr/>

    <div class="row table-responsive">
        <h5 class="mb-3">Awarded Volunteers</h5>
        <cl:searchBox searchWhat="Users" placeholder="Search users" id="searchBox"/>
        <table class="table table-hover align-middle border-top">
            <thead class="table-light">
            <tr class="fs-7 text-uppercase text-muted border-bottom">
                <th>User</th>
                <th>Awarded</th>
                <th class="text-center">Notified</th>
                <th class="text-center">Currently Eligible</th>
                <th class="text-end"><span class="visually-hidden">Actions</span></th>
            </tr>
            </thead>
            <tbody class="fs-7">
            <g:each in="${achievementDescriptionInstance.awards.sort { it.awarded }}" var="award">
                <tr data-user-id="${award.user.userId}" data-award-id="${award.id}">
                    <td>${award.user.displayName}</td>
                    <td>
                        ${award.awarded}
                    </td>
                    <td class="text-center">
                        <web:badge badge="${award.userNotified ? 'success' : 'default'}">
                            ${award.userNotified ? 'Yes' : 'No'}
                        </web:badge>
                    </td>
                    <td class="eligible-column text-center"><i class="bi bi-gear-fill icon-spin ajax-spinner" aria-hidden="true"></i></td>
                    <td class="text-end">
                        <button class="btn btn-sm btn-danger rmAward" aria-label="Remove award"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                    </td>
                </tr>
            </g:each>
            </tbody>
        </tabLe>
        <div class="col-12">
            <cl:returnToTopButton/>
        </div>
    </div>


</div>
<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script>
$(function($) {

    let ids = <cl:json value="${achievementDescriptionInstance.awards*.user*.id}"/>;

    const checkAwardUrl = "${createLink(controller: 'achievementDescription', action: 'checkAward', id: achievementDescriptionInstance.id)}";

    function hydrateEligibleColumn() {
        let i, j, temparray, chunk = 20;
        for (i = 0,j = ids.length; i < j; i += chunk) {
            temparray = ids.slice(i, i + chunk);
            $.getJSON(checkAwardUrl, {ids: temparray})
            .done(function(data) {
                for (let k in data){
                    if (data.hasOwnProperty(k)) {
                        const val = data[k];
                        const selector = '[data-user-id="' + k + '"] td.eligible-column';
                        let selection = $(selector);
                        // selection.html(val.toString());
                        selection.html(printEligibleResponse(val.toString()));
                    }
                }
            });
        }
    }

    function printEligibleResponse(isEligible) {
        const yesBadge = '<web:badge badge="success">Yes</web:badge>';
        const noBadge = '<web:badge badge="light">No</web:badge>';
        return isEligible === 'true' ? yesBadge : noBadge;
    }

    hydrateEligibleColumn();

    $('#searchBox').keyup(function() {
        let searchTerm = $(this).val().toLowerCase();
        if (searchTerm.length > 0) {
            $('table tbody tr').each(function() {
                let userName = $(this).find('td:first').text().toLowerCase();
                if (userName.indexOf(searchTerm) === -1) {
                    $(this).hide();
                } else {
                    $(this).show();
                }
            });
        } else {
            $('table tbody tr').show();
        }
    });

    const removeAwardUrl = "${createLink(controller: 'achievementDescription', action: 'unaward', id: achievementDescriptionInstance.id)}";

    $('[data-award-id]').on('click', 'button.rmAward', function(event) {
        console.log(event);
        $.ajax(removeAwardUrl, {
            type: 'post',
            data: {
                ids: [ event.delegateTarget.dataset.awardId ]
            }
        }).done(function (data) {
            event.delegateTarget.remove();
        }).fail(function (e) {
            alert("Couldn't remove award, please refresh the page and try again.");
        });
    });

    const url = "${createLink(controller: 'achievementDescription', action: 'findEligibleUsers', id: achievementDescriptionInstance.id)}";

    labelAutocomplete("#user", url, '#ajax-spinner', function(item) {
        $('#userId').val(item.userId);
        $('#awardButton').click();
        return null;
    }, 'displayName');
});
</asset:script>
</body>
</html>
