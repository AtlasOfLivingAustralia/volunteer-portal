<%@ page import="au.org.ala.volunteer.User" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'user.admin.label', default: 'User')}"/>
    <title><cl:pageTitle title="${g.message(code:"institutionMessage.optout.title", default:"Opt out of Institution Communications")}" /></title>
    <asset:stylesheet src="label-autocomplete"/>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'institutionMessage.optout.title', default: 'Opt out of Institution Communications')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]
    %>

</cl:headerContent>
<div class="container" role="main">

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Volunteer Communication Opt-out</h4>
            <p class="card-subtitle text-muted small mb-0">
                Add users to the communication opt-out list to prevent them from receiving communications from the Volunteer Portal. This is useful for excluding test users or other accounts that should not be contacted.
            </p>
        </div>
        <div class="card-body">
            <g:form controller="user" action="addUserOptOut" method="POST">
                <input id="userId" name="userId" type="hidden" value="${userId}"/>
                <label class="form-label fw-semibold" for="user">Add User</label>
                <div class="input-group">
                    <input class="form-control" id="user" type="text" placeholder="Enter user's name" value="${displayName}" required="required" autocomplete="off"/>
                    <input type="submit" class="save btn btn-primary" id="addButton" value="${message(code: 'default.button.add.label', default: 'Add User')}"/>
                </div>
                <div id="add-user-help-block" class="form-text mt-1">
                    Select a user from the suggestions, then press Enter or click Add User to add them to the ineligible list.
                </div>
            </g:form>
        </div>
    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Users who have opted-out</h4>
        </div>
        <div class="card-body">
            <div class="row mb-1">
                <cl:searchBox id="search-user" searchWhat="Ineligible Users" placeholder="Filter users" />
            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: userList.size() ?: 0, format: '###,###')} ${entityName}s found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="user.displayName"
                                              title="${message(code: 'user.displayName.label')}"
                                              params="${params}"/>

                            <g:sortableColumn property="dateCreated"
                                              title="${message(code: 'optout.dateCreated.label')}"
                                              params="${params}"/>

                            <th class="text-end">Action</th>
                        </tr>
                        </thead>
                        <tbody class="fs-7" id="user-list">
                        <g:each in="${userList}" status="i" var="userOptOut">
                            <tr class="user">
                                <td class="align-middle">
                                    ${userOptOut.user.displayName} <span style="color: #bbbbbb;">(${userOptOut.user.email})</span>
                                </td>
                                <td  class="align-middle"><g:formatDate type="date" style="medium" date="${userOptOut.dateCreated}"/></td>
                                <td class="text-end">
                                    <!-- Delete Record -->
                                    <button role="button" class="btn btn-danger btn-sm delete-optout"
                                            data-user-name="${userOptOut.user.displayName}"
                                            data-href="${createLink(controller: "user", action: "deleteOptOut", id: userOptOut.id, params: params)}"
                                            title="Delete opt-out request" aria-label="Delete opt-out request"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

</div>

<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script type="text/javascript">
    jQuery(function($) {
        $.extend({
            postGo: function(url, params) {
                var $form = $("<form>")
                    .attr("method", "post")
                    .attr("action", url);
                $.each(params, function(name, value) {
                    $("<input type='hidden'>")
                        .attr("name", name)
                        .attr("value", value)
                        .appendTo($form);
                });
                $form.appendTo("body");
                $form.submit();
            }
        });

        const url = "${createLink(controller: 'user', action: 'listUsersForJson')}";
        labelAutocomplete("#user", url, '#ajax-spinner', function(item) {
            $('#userId').val(item.userId);
            return null;
        }, 'displayName', true);

        $('.delete-optout').click(function(e) {
            var $this = $(this);
            var href = $this.data('href');
            var name = $this.data('user-name');
            bvp.confirm("Are you sure you wish to delete the opt-out request for \"" + name + "\"?", function() {
                $.postGo(href);
            });
        });

        $('#search-user').on('input', function () {
            let filter = $(this).val().toLowerCase();
            $('#user-list tr.user').each(function () {
                let userName = $(this).find('td:nth-child(1)').text().toLowerCase();
                $(this).toggle(userName.includes(filter));
            });
        });
    });
</asset:script>
</body>
</html>
