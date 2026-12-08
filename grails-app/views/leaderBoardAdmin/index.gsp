<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="leaderBoardAdmin.label" default="Honour Board Configuration"/></title>
    <asset:stylesheet src="label-autocomplete.css"/>
    <asset:stylesheet src="typeahead.css"/>
    <style>
        li.user > span {
            margin-right: 5px;
        }
        i.icon-remove {
            cursor: pointer;
        }
    </style>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.leaderboardadmin.label', default: 'Honour Board Configuration')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]
    %>
</cl:headerContent>

<div class="container">
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Honour Board Exclusions</h4>
            <p class="card-subtitle text-muted small mb-0">
                Add users to the ineligible list to prevent them from appearing in the Honour Board. This is useful for excluding test users or other accounts that should not be displayed.
            </p>
        </div>

        <div class="card-body">
            <form id="add-user-form">
                <label class="form-label fw-semibold" for="add-user">Add User:</label>
                <div class="input-group">
                    <input id="add-user" type="text" autocomplete="off" class="form-control typeahead"
                           user-search-url="${createLink(controller: 'leaderBoardAdmin', action: 'findEligibleUsers')}"
                           user-add-url="${createLink(controller: 'leaderBoardAdmin', action: 'addIneligibleUser')}"
                           user-remove-url="${createLink(controller: 'leaderBoardAdmin', action: 'removeIneligibleUser')}"
                            placeholder="Joe Bloggs" aria-describedby="add-user-help-block"/>
                    <button class="btn btn-primary" type="submit" id="add-user-button" disabled>Add User</button>
                </div>
                <div id="add-user-help-block" class="form-text mt-1">
                    Select a user from the suggestions, then press Enter or click Add User to add them to the ineligible list.
                </div>
            </form>
        </div>
    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Ineligible Honour Board users</h4>
        </div>
        <div class="card-body">
            <div class="row mb-2">
                <cl:searchBox id="search-user" searchWhat="Ineligible Users" placeholder="Filter users"/>
            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: users.size() ?: 0, format: '###,###')} Users found</web:badge>
                </div>
            </div>
            <div class="row mb-2">
                <div class="col-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                            <tr class="fs-7 text-uppercase text-muted border-bottom">
                                <th>ID</th>
                                <th>User</th>
                                <th class="text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody class="fs-7" id="user-list">
                            <g:each in="${users}" var="user">
                                <tr class="user">
                                    <td>${user.userId}</td>
                                    <td>${user.displayName}</td>
                                    <td class="text-end">
                                        <g:set var="actionLabel" value="${(user.userId == 'system') ? 'System user cannot be removed' : 'Remove user from ineligible list'}"/>
                                        <button type="button" class="btn btn-sm btn-danger" data-user-id="${user.userId}" ${ (user.userId == 'system') ? 'disabled' : '' } title="${actionLabel}" aria-label="${actionLabel}">
                                            <i  class="bi bi-x-lg" aria-hidden="true"></i>
                                        </button>

                                    </td>
                                </tr>
                            </g:each>
                        </tbody>
                    </table>
                </div>
            </div>
            <button class="btn btn-sm btn-outline-secondary float-end" onclick="window.scrollTo({ top: 0, behavior: 'smooth' });"><i class="bi bi-arrow-up" aria-hidden="true"></i> Return to top</button>
        </div>
    </div>
</div>
<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script>
    $(function ($) {
        const $userInput = $('#add-user');
        const $addButton = $('#add-user-button');
        let selectedUser = null;
        let addingUser = false;

        labelAutocomplete("#add-user", $userInput.attr('user-search-url'), '#ajax-spinner', function (item) {
            selectedUser = item;
            $addButton.prop('disabled', addingUser);
        }, 'displayName');

        $userInput.on('input', function () {
            selectedUser = null;
            $addButton.prop('disabled', true);
        });

        $('#add-user-form').on('submit', function (e) {
            e.preventDefault();
            if (!selectedUser || addingUser) {
                return;
            }

            let item = selectedUser;
            addingUser = true;
            $addButton.prop('disabled', true);
            $.ajax($userInput.attr('user-add-url'), {type: 'POST', data: {id: item.userId}})
                    .done(function () {
                $("<tr>", {class: "user"})
                        .append($("<td>").text(item.userId))
                        .append($("<td>").text(item.displayName))
                        .append(
                        $("<td>", {class: "text-end"}).append(
                                $("<button>", {
                                    type: "button",
                                    class: "btn btn-sm btn-danger",
                                    "data-user-id": item.userId,
                                    title: "Remove user from ineligible list",
                                    "aria-label": "Remove user from ineligible list"
                                }).append($("<i>", {class: "bi bi-x-lg"}))
                        )
                )
                        .appendTo("#user-list");

                if (selectedUser === item) {
                    selectedUser = null;
                    $userInput.typeahead('val', '');
                }
                bvp.alert("User successfully added to the ineligible list");
            })
                    .fail(function () {
                bvp.alert("Couldn't add user to the ineligible list");
            })
                    .always(function () {
                addingUser = false;
                $addButton.prop('disabled', !selectedUser);
            });
        });

        function showSpinner() {
            $('#ajax-spinner').removeClass('d-none');
        }

        function hideSpinner() {
            $('#ajax-spinner').addClass('d-none');
        }

        function onDeleteClick(e) {
            showSpinner();
            let button = $(e.currentTarget);
            bvp.confirm("Are you sure you want to remove this user from the ineligible list?", function () {
                $.ajax($userInput.attr('user-remove-url'), {type: 'POST', data: {id: button.attr('data-user-id')}})
                    .done(function (data) {
                        button.closest("tr").remove();
                        bvp.alert("User successfully removed from the ineligible list");
                    })
                    .fail(function () {
                        bvp.alert("Couldn't remove user from the ineligible list");
                    })
                    .always(hideSpinner);
            });
            hideSpinner();
        }

        $('#user-list').on('click', '.user button', onDeleteClick);

        $('#search-user').on('input', function () {
            let filter = $(this).val().toLowerCase();
            $('#user-list tr.user').each(function () {
                let userName = $(this).find('td:nth-child(2)').text().toLowerCase();
                $(this).toggle(userName.includes(filter));
            });
        });
    });

</asset:script>

</body>
</html>
