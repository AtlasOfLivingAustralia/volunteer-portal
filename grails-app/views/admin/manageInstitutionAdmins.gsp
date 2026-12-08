<%@ page import="au.org.ala.volunteer.Institution" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="admin.institution-admin.label" default="Administration - Institution Admin"/></title>
    <asset:stylesheet src="label-autocomplete"/>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.institution-admin.label', default: 'Institution Admin')}" selectedNavItem="bvpadmin">
<%
    pageScope.crumbs = [
        [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
    ]
%>
</cl:headerContent>

<g:render template="/common/notificationAlert"
          model="[style: 'danger', initiallyVisible: false,
                  alertTitle: message(code: 'default.success.label', default: 'Success'),
                  alertDescription: 'Status message']"/>

<div class="container">
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Add new Institution Admin</h4>
            <p class="card-subtitle text-muted small mb-0 mt-2">
                Select the institution and enter the user's name or email address. The system will search for a users
                that match the search. <br>
                If no users appear, enter the email address and click the 'Add' button to search the ALA's CAS
                Authorisation system and import them into DigiVol.
            </p>
        </div>
        <g:form controller="admin" action="addInstituionAdmin" method="POST">
            <div class="card-body">

                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label fw-semibold" for="user">User name</label>
                        <input class="form-control" id="user" name="userSearch" type="text" placeholder="Search for user..." value="${displayName}" required="required" autocomplete="new-password"/>
                        <i id="ajax-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                        <input id="userId" name="userId" type="hidden" value="${userId}"/>
                    </div>
                    <div class="col-md-6">
                        <label for="institution" class="form-label fw-semibold">Institution</label>
                        <g:select class="form-select" name="institution" required="required" from="${Institution.listApproved([sort: 'name', order: 'asc'])}"
                                  optionKey="id"
                                  value="${params?.institution}" noSelection="['':'- Select an Institution -']"/>
                    </div>
                    <div class="col-12 text-start">
                        <input type="submit" class="save btn btn-sm btn-primary" id="addButton"
                               value="${message(code: 'default.button.add.label', default: 'Add Admin role to user')}"/>
                    </div>
                </div>

            </div>
        </g:form>
    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Maintain Institution Admins</h4>
        </div>

        <div class="card-body">
            <div id="maintain-message">

            </div>

            <div class="row">
                <div class="col-md-5">
                    <g:form controller="admin" action="manageInstitutionAdmins" method="GET">
                        <g:select class="form-select" name="institution" from="${Institution.listApproved([sort: 'name', order: 'asc'])}"
                                  optionKey="id"
                                  value="${params?.institution}" noSelection="['':'- Filter by Institution -']" onchange="submit()" />
                    </g:form>
                </div>
                <div class="col-md-5">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Institution Admins" placeholder="Search Institution Admins..." />
                </div>
                <div class="col-md-2 text-end">
                    <a class="btn btn-sm btn-outline-secondary" href="${createLink(controller: 'admin', action: 'manageInstitutionAdmins')}">Reset</a>
                </div>
            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: institutionAdminRoles.size() ?: 0, format: '###,###')} Users found</web:badge>
                </div>
            </div>
            <div class="row mt-2">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top" id="institution-admins-table">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <th><span><g:message code="admin.institution-admin.name.label" default="Name" /></span></th>
                            <th><span><g:message code="admin.institution-admin.institution.label" default="Institution" /></span></th>
                            <th><span><g:message code="admin.institution-admin.createdby.label" default="Added By" /></span></th>
                            <th><span><g:message code="admin.institution-admin.dateadded.label" default="Date Added" /></span></th>
                            <th>Action</th>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${institutionAdminRoles}" var="userRole" status="i">
                            <tr id="userRole_${userRole.id}">

                                <td class="role-user" width="20%">${userRole.user?.displayName}</td>
                                <td width="40%">${userRole.institution?.name}</td>
                                <td width="20%">${userRole.createdBy?.displayName}</td>
                                <td width="20%"><g:formatDate format="yyyy-MM-dd HH:mm" date="${userRole.dateCreated}"/></td>
                                <td width="10%">
                                    <button class="btn btn-sm btn-danger deleteRole" userRoleId="${userRole.id}" aria-label="Remove institution administrator">
                                        <i class="bi bi-x-lg" aria-hidden="true"></i>
                                    </button>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
    <div class="row">
        <div class="col-12 mb-3">
            <cl:returnToTopButton/>
        </div>
    </div>

</div>
</body>

<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script type="text/javascript">
$(function($) {
    const url = "${createLink(controller: 'user', action: 'listUsersForJson')}";
    const PAGE_PARAMS = ['institution', 'userRoleId'];

    labelAutocomplete("#user", url, '#ajax-spinner', function(item) {
        $('#userId').val(item.userId);
        return null;
    }, 'displayName');

    $(".deleteRole").click(function (e) {
        e.preventDefault();
        const id = $(this).attr("userRoleId");
        const roleUser = $(this).closest('tr').find('.role-user').html().trim();

        if (id) {
            let confirmMsg = 'Are you sure you wish to delete the Institution Admin role for ' + roleUser + '?';

            bvp.confirm(confirmMsg, function() {
                let url = "${createLink(controller: 'admin', action: 'deleteUserRole')}";
                url = bvp.getNewLink(url, window.location.search, PAGE_PARAMS, {userRoleId: id});
                window.location = url;
            });
        } else {
            bvp.notification("Unable to delete User Role due to missing information. Please contact DigiVol Admins.", "danger", 4000);
        }
    });

    // Filter rows in the table when typing into #searchbox
    $('#searchbox').on('input', function() {
        let searchTerm = $(this).val().toLowerCase();
        $('#institution-admins-table tbody tr').each(function() {
            let adminName = $(this).find('.role-user').text().toLowerCase();
            $(this).toggle(adminName.indexOf(searchTerm) !== -1);
        });
    });


});
</asset:script>
</body>
</html>