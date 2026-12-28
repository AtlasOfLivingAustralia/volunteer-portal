<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="institution-admins">
    <title><cl:pageTitle title="${message(code: 'admin.institution-admin.label', default: 'Institution Admins')}"/></title>
    <asset:stylesheet src="label-autocomplete"/>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'admin.institution-admin.label', default: 'Institution Admins')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'admin.institution-admin.label', default: 'Institution Admins')}</h1>
            <p class="text-body-secondary mb-0">Assign and manage institution administrator roles.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <button type="button" class="btn btn-primary"
                    data-bs-toggle="collapse" data-bs-target="#addInstitutionAdmin"
                    aria-expanded="false" aria-controls="addInstitutionAdmin">
                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>Add Institution Admin
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<g:render template="/common/notificationAlert"
          model="[style: 'danger', initiallyVisible: false,
                  alertTitle: message(code: 'default.success.label', default: 'Success'),
                  alertDescription: 'Status message']"/>

<div>
    <div class="collapse mb-4" id="aboutPage">
        <div class="card shadow-sm">
            <div class="card-body small">
                <p>Assign institution administrator roles to existing DigiVol users or import a user from the ALA CAS system.</p>
                <p class="mb-0">Filter by institution or search the list by administrator name. Use the remove action to revoke a role.</p>
            </div>
        </div>
    </div>

    <div class="collapse mb-4" id="addInstitutionAdmin">
        <g:form controller="admin" action="addInstituionAdmin" method="POST">
            <div class="card shadow-sm">
                <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Add new Institution Admin</h2>
                <div class="card-body">
                    <p class="small text-body-secondary">
                        Select the institution and enter the user's name or email address. If no users appear, enter the email address to search the ALA CAS authorisation system and import them into DigiVol.
                    </p>
                    <div class="row g-3">
                        <div id="typeahead-row" class="mb-3">
                            <label class="form-label fw-semibold" for="user">User name</label>
                            <input class="form-control" id="user" name="userSearch typeahead" type="text" placeholder="Search for user..." value="${displayName}" required="required" autocomplete="new-password"/>
                            <i id="ajax-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                            <input id="userId" name="userId" type="hidden" value="${userId}"/>
                        </div>

                        <div class="mb-3">
                            <label for="institution" class="form-label fw-semibold">Institution</label>
                            <g:select class="form-select" name="institution" required="required" from="${Institution.listApproved([sort: 'name', order: 'asc'])}"
                                      optionKey="id"
                                      value="${params?.institution}" noSelection="['':'- Select an Institution -']"/>
                        </div>
                    </div>
                </div>
            </div>
            <div class="d-flex align-items-center gap-2 mt-4">
                <input type="submit" class="save btn btn-primary" id="addButton"
                       value="${message(code: 'default.button.add.label', default: 'Add Admin role to user')}"/>
            </div>
        </g:form>
    </div>

    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row g-2 mb-2">
                <div class="col-lg-5">
                    <g:select class="form-select" name="institutionFilter" from="${Institution.listApproved([sort: 'name', order: 'asc'])}"
                              optionKey="id"
                              value="${params?.institution}" noSelection="['':'- Filter by Institution -']" />
                </div>
                <div class="col-lg-5">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Institution Admins" placeholder="Search Institution Admins..." />
                </div>
                <div class="col-lg-2 d-grid">
                    <a class="btn btn-outline-secondary" href="${createLink(controller: 'admin', action: 'manageInstitutionAdmins')}">Reset</a>
                </div>
            </div>
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: institutionAdminRoles.size() ?: 0, format: '###,###')} Users found</web:badge>
                </div>
            </div>
        </div>

        <div class="card-body">
            <div id="maintain-message">

            </div>
            <div class="table-responsive">
                <table class="table table-hover align-middle border-top mb-3 dv-table" id="institution-admins-table" style="width: 100%; min-width: 800px; table-layout: fixed;">
                    <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-body-secondary">
                        <th scope="col" style="width: 25%;"><g:message code="admin.institution-admin.name.label" default="Name" /></th>
                        <th scope="col" style="width: 25%;"><g:message code="admin.institution-admin.institution.label" default="Institution" /></th>
                        <th scope="col" style="width: 20%;"><g:message code="admin.institution-admin.createdby.label" default="Added By" /></th>
                        <th scope="col" style="width: 20%;"><g:message code="admin.institution-admin.dateadded.label" default="Date Added" /></th>
                        <th scope="col" class="text-end" style="width: 10%;"><span class="visually-hidden">Actions</span></th>
                    </tr>
                    </thead>
                    <tbody class="fs-7">
                    <g:each in="${institutionAdminRoles}" var="userRole">
                        <tr id="userRole_${userRole.id}">
                            <td class="role-user text-truncate">${userRole.user?.displayName}</td>
                            <td class="text-truncate">${userRole.institution?.name}</td>
                            <td class="text-truncate">${userRole.createdBy?.displayName}</td>
                            <td class="text-nowrap"><g:formatDate format="yyyy-MM-dd HH:mm" date="${userRole.dateCreated}"/></td>
                            <td class="text-end">
                                <div class="btn-group btn-group-sm">
                                    <button type="button" class="btn btn-danger deleteRole" userRoleId="${userRole.id}" aria-label="Remove institution administrator">
                                        <i class="bi bi-x-lg" aria-hidden="true"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </g:each>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <div class="row">
        <div class="col-12 mb-3">
            <cl:returnToTopButton/>
        </div>
    </div>

</div>

<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script type="text/javascript">
    $(function($) {
        const url = "${createLink(controller: 'user', action: 'listUsersForJson')}";
        const PAGE_PARAMS = ['institution', 'userRoleId'];

        labelAutocomplete("#user", url, '#ajax-spinner', function(item) {
            $('#userId').val(item.userId);
            return null;
        }, 'displayName', true);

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

        // Filter by institution
        $('select[name="institutionFilter"]').change(function() {
            const institutionId = $(this).val();
            let url = "${createLink(controller: 'admin', action: 'manageInstitutionAdmins')}";
            url = bvp.getNewLink(url, window.location.search, PAGE_PARAMS, {institution: institutionId});
            window.location = url;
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