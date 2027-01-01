<%@ page import="au.org.ala.volunteer.Institution" %>
<%@ page import="au.org.ala.volunteer.Role" %>
<%@ page import="au.org.ala.volunteer.Project" %>
<%@ page import="au.org.ala.volunteer.BVPRole" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="user-roles">
    <title><cl:pageTitle title="${message(code: 'admin.user.role.label', default: 'Manage User Roles')}"/></title>
    <asset:stylesheet src="label-autocomplete"/>
    <link href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.css" rel="stylesheet">
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'admin.user.role.label', default: 'Manage User Roles')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'admin.user.role.label', default: 'Manage User Roles')}</h1>
            <p class="text-body-secondary mb-0">Manage validator and forum moderator roles across institutions and expeditions.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <button type="button" class="btn btn-primary"
                    data-bs-toggle="collapse" data-bs-target="#addUserRole"
                    aria-expanded="false" aria-controls="addUserRole">
                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>Add User Role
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
                <p>Use this page to manage validator and forum moderator roles for users within institutions and expeditions.</p>
                <ul>
                    <li><b>Filter by institution:</b> Select an institution to show its roles.</li>
                    <li><b>Filter by expedition:</b> Search expedition names within your institutions and select a result.</li>
                    <li><b>Filter by role level:</b> Show institution or expedition roles.</li>
                    <li><b>Filter by user:</b> Search by name and select a result. The number beside each user's name is their internal DigiVol ID, which can distinguish users with the same name.</li>
                    <li>Combine filters as needed, then select Apply. Select Reset to clear all filters.</li>
                </ul>
                <p class="mb-0">An institution-level role covers all expeditions at that institution, so the same role cannot also be assigned at expedition level.</p>
            </div>
        </div>
    </div>

    <div class="collapse mb-4" id="addUserRole">
        <g:form controller="admin" action="addUserRole" method="POST">
            <div class="card shadow-sm">
                <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Add new User Role</h2>
                <div class="card-body">
                    <p class="small text-body-secondary">
                        Add a validator or forum moderator role for a user at institution or expedition level.
                        <a data-bs-toggle="collapse" href="#collapseInstructions" aria-expanded="false" aria-controls="collapseInstructions">View instructions</a>.
                    </p>
                    <div class="collapse mb-3" id="collapseInstructions">
                        <div class="card card-body bg-light border">
                            <p>To add a user to a new role:</p>
                            <ol>
                                <li>Select the role type (validator or forum moderator).</li>
                                <li>Select whether the role applies to an institution or an expedition.</li>
                                <li>Select the specific institution or expedition.</li>
                                <li>Enter the user's name, choose the matching user from the search results, then save.</li>
                            </ol>
                            <p class="mb-0">An institution-level role covers all expeditions at that institution, so the same role cannot also be assigned at expedition level.</p>
                        </div>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6 form-group required typeahead-cell">
                            <label for="user" class="form-label fw-semibold">User's Name</label>
                            <input class="form-control" id="user" type="text" placeholder="Enter user's name" value="${displayName}" required="required" autocomplete="off"/>
                            <i id="ajax-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                            <input id="userId" name="userId" type="hidden" value="${userId}"/>
                        </div>
                        <div class="col-md-6 form-group required">
                            <label class="form-label fw-semibold" for="userRole_role">Role Type</label>
                            <g:select name="userRole_role" from="${Role.findAllByNameInList([BVPRole.VALIDATOR, BVPRole.FORUM_MODERATOR])}"
                                      optionKey="id" class="form-select" required="required" optionValue="name"
                                      noSelection="['':'- Select a Role -']" />
                        </div>
                        <div class="col-12">
                            <div class="form-check">
                                <input class="form-check-input" name="opt" id="byInstitution" type="radio" value="byinst" checked="checked" />
                                <label class="form-check-label" for="byInstitution">Institution</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" name="opt" id="byProject" type="radio" value="byproj" />
                                <label class="form-check-label" for="byProject">Expedition</label>
                            </div>
                        </div>
                        <div class="col-12 form-group required">
                            <div class="s1 byinst">
                                <label for="institution" class="form-label fw-semibold">Institution</label>
                                <g:select class="form-select" name="institution" from="${institutionList}"
                                          optionKey="id" id="byinst" data-live-search="true"
                                          value="${params?.institution}" noSelection="['':'- Select an Institution -']"/>
                            </div>
                            <div class="s1 byproj">
                                <label for="project" class="form-label fw-semibold">Expedition</label>
                                <g:select name="project" from="${projectList}" id="byproj"
                                          optionKey="id"
                                          optionValue="featuredLabel" data-live-search="true"
                                          noSelection="${['': '- Select an Expedition -']}" />
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="d-flex align-items-center gap-2 mt-4">
                <input type="submit" class="save btn btn-primary" id="addButton"
                       value="${message(code: 'default.button.add.label', default: 'Add Role to user')}"/>
            </div>
        </g:form>
    </div>


    <div class="card shadow-sm mb-4">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row g-2 mb-2">
                <div class="col-lg-6">
                    <label class="visually-hidden" for="institution">Filter by institution</label>
                    <g:select class="form-select" name="institution" id="institution" from="${institutionList}"
                              optionKey="id"
                              value="${params?.institution}" noSelection="['':'- Filter by Institution -']" />
                </div>
                <div class="col-lg-6 typeahead-cell">
                    <label class="visually-hidden" for="searchbox">Filter by expedition</label>
                    <g:set var="displayProjectFilter" value="${params.q ? URLDecoder.decode(params.q as String, "UTF-8") : ''}"/>
                    <input type="text" id="searchbox" class="form-control" value="${displayProjectFilter}" placeholder="Filter by Expedition..." autocomplete="off"/>
                    <input type="hidden" id="filter-expeditionId" name="filterExpeditionId" value="${params.expeditionId}"/>
                    <i id="ajax-filter-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                </div>
            </div>
            <div class="row g-2 mb-2">
                <div class="col-lg-5">
                    <label class="visually-hidden" for="roleLevel">Filter by role level</label>
                    <g:select class="form-select" name="roleLevel"
                              from="${[institution: 'Institution', expedition: 'Expedition']}"
                              optionKey="key" optionValue="value" value="${params.roleLevel}"
                              noSelection="['':'- Filter by Role Level -']"/>
                </div>
                <div class="col-lg-5 typeahead-cell">
                    <input type="text" id="user-searchbox" class="form-control" value="${displayUserFilter}" placeholder="Filter by User..." autocomplete="off"/>
                    <label class="visually-hidden" for="user-searchbox">Filter by User</label>
                    <input id="filter-userId" name="filterUserId" type="hidden" value="${filterUserId}"/>
                    <i id="ajax-filter-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                </div>
                <div class="col-lg-2 d-flex gap-2">
                    <button type="button" class="btn btn-secondary flex-grow-1" id="apply-filter">Apply</button>
                    <a class="btn btn-outline-secondary"
                       href="${createLink(controller: 'admin', action: 'manageUserRoles')}">Reset</a>
                </div>
            </div>
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: userRoleTotalCount ?: 0, format: '###,###')} User roles found</web:badge>
                </div>
            </div>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover align-middle border-top mb-3 dv-table" style="width: 100%; min-width: 1100px; table-layout: fixed;">
                    <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-body-secondary">
                        <th scope="col" style="width: 17%;"><g:message code="admin.user.role.name.label" default="Name" /></th>
                        <th scope="col" style="width: 14%;"><g:message code="admin.user.role.role.label" default="Role" /></th>
                        <th scope="col" style="width: 13%;"><g:message code="admin.user.role.level.label" default="Role Level" /></th>
                        <th scope="col" style="width: 24%;"><g:message code="admin.user.role.level.name.label" default="Institution/Expedition" /></th>
                        <th scope="col" style="width: 15%;"><g:message code="admin.user.role.createdby.label" default="Added By" /></th>
                        <th scope="col" style="width: 13%;"><g:message code="admin.user.role.dateadded.label" default="Date Added" /></th>
                        <th scope="col" class="text-end" style="width: 4%;"><span class="visually-hidden">Actions</span></th>
                    </tr>
                    </thead>
                    <tbody class="fs-7">
                    <g:each in="${userRoleList}" var="userRole" status="i">
                        <tr id="userRole_${userRole.id}">

                            <td class="role-user text-nowrap">${userRole.user?.displayName} <span class="text-body-secondary">(${userRole.user?.id})</span></td>
                            <td class="role-name"><g:if test="${userRole.role.name == BVPRole.FORUM_MODERATOR}">Forum Moderator</g:if><g:else>Validator</g:else></td>
                            <td class="role-level"><g:if test="${userRole.project}">Expedition</g:if><g:else>Institution</g:else></td>
                            <td class="role-level-name text-truncate">
                                <g:if test="${userRole.project}">
                                    <g:link controller="project" action="editGeneralSettings" id="${userRole.project.id}">${userRole.project.name}</g:link>
                                </g:if>
                                <g:elseif test="${userRole.institution}">
                                    <g:link controller="institutionAdmin" action="edit" id="${userRole.institution.id}">${userRole.institution.name}</g:link>
                                </g:elseif>
                            </td>
                            <td class="text-nowrap">${userRole.createdBy?.displayName}</td>
                            <td class="text-nowrap"><g:formatDate format="yyyy-MM-dd HH:mm" date="${userRole.dateCreated}"/></td>
                            <td class="text-end">
                                <div class="btn-group btn-group-sm">
                                    <button type="button" class="btn btn-danger deleteRole"
                                            userRoleId="${userRole.id}" aria-label="Delete Role from User">
                                        <i class="bi bi-x-lg" title="Delete Role from User" aria-hidden="true"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </g:each>
                    </tbody>
                </table>
                <cl:paginate total="${userRoleTotalCount ?: 0}" action="manageUserRoles" params="${params}"/>
            </div>
        </div>
    </div>
</div>
<asset:javascript src="bvp-select.js" asset-defer="" />
<script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>
<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script type="text/javascript"  asset-defer="">
$(function($) {
    const USER_API = "${createLink(controller: 'user', action: 'listUsersForJson')}";
    const PROJECT_API = "${createLink(controller: 'project', action: 'listProjectsForJson')}";
    const PAGE_PARAMS = ['institution', 'userid', 'q', 'projectId', 'userRoleId', 'roleLevel', 'offset'];

    toggleInstitutionProject();

    $("input:radio").click(function() {
        toggleInstitutionProject();
    });

    function toggleInstitutionProject() {
        if ($('#byInstitution').is(':checked')) {
            $('.s1').hide();
            $('.byinst').show();
            // Switch required attribute to the institution select and remove from the project select
            $('#byinst').attr('required', 'required');
            $('#byproj').removeAttr('required');
        } else if ($('#byProject').is(':checked')) {
            $('.s1').hide();
            $('.byproj').show();
            // Switch required attribute to the project select and remove from the institution select
            $('#byproj').attr('required', 'required');
            $('#byinst').removeAttr('required');
        }
    }

    function projectSelectOptions() {
        const base = {
            create: false,
            persist: false,
            allowEmptyOption: true,
            searchField: ['text'],
            placeholder: 'Select an Expedition...'
        };

        return base;
    }

    bvpSelect.init('#byproj', projectSelectOptions());

    labelAutocomplete("#user", USER_API, '#ajax-spinner', function(item) {
        $('#userId').val(item.userId);
        return null;
    }, 'displayName', true);

    labelAutocomplete("#user-searchbox", USER_API, '#ajax-filter-spinner', function(item) {
        $('#filter-userId').val(item.id);
        return null;
    }, 'displayName', true);

    labelAutocomplete("#searchbox", PROJECT_API, '#ajax-filter-spinner', function(item) {
        $('#filter-expeditionId').val(item.id);
        return null;
    }, 'name');

    $(".deleteRole").click(function (e) {
        e.preventDefault();
        let id = $(this).attr("userRoleId");
        const roleLevel = $(this).closest('tr').find('.role-level').html().trim();
        let roleUser = $(this).closest('tr').find('.role-user').clone();
        roleUser = $.trim($("span", roleUser).remove().end().html());
        const roleName = $(this).closest('tr').find('.role-name').html().trim();
        let roleLevelName = $(this).closest('tr').find('.role-level-name').find('a').html();

        if (id) {
            let confirmMsg = 'Are you sure you wish to delete the '+ roleLevel +' '+ roleName +' role for ' +
                roleUser + (roleLevelName ? ' and the '+ roleLevel + ' "' + roleLevelName + '"?' : '');

            bvp.confirm(confirmMsg, function() {
                let url = "${createLink(controller: 'admin', action: 'deleteUserRole').encodeAsJavaScript()}";
                url = bvp.getNewLink(url, window.location.search, PAGE_PARAMS, {userRoleId: id});
                window.location = url;
            });
        } else {
            bvp.notification("Unable to delete User Role due to missing information. Please contact DigiVol Admins.", "danger", 4000);
        }

    });


    const BASE_URL = "${createLink(controller: 'admin', action: 'manageUserRoles')}";

    $("#searchbox").keydown(function(e) {
        if (e.keyCode === 13) {
            bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
        }
    });

    $("#user-searchbox").keydown(function(e) {
        if (e.keyCode === 13) {
            // doSearch();
            e.preventDefault();
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {userid: $('#filter-userId').val()});
        }
    });

    $('#apply-filter').click(function(e) {
        e.preventDefault();
        const updateParams = {
            institution: $('#institution').val(),
            q: encodeURIComponent($('#searchbox').val()),
            projectId: $('#filter-expeditionId').val(),
            userid: $('#filter-userId').val(),
            roleLevel: $('#roleLevel').val(),
            offset: null
        }
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, updateParams);
    });

});
</asset:script>
</body>
</html>