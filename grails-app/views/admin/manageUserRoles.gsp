<%@ page import="au.org.ala.volunteer.Institution" %>
<%@ page import="au.org.ala.volunteer.Role" %>
<%@ page import="au.org.ala.volunteer.Project" %>
<%@ page import="au.org.ala.volunteer.BVPRole" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="admin.user.role.label" default="Administration - User Roles"/></title>
    <asset:stylesheet src="label-autocomplete"/>
    <style>
        table {
            font-size: 0.9em;
        }
    </style>
    <link href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.css" rel="stylesheet">
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'user.role.label', default: 'User Role')}" selectedNavItem="bvpadmin">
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
            <h4 class="card-title mb-1 fw-bold text-dark">Add new User Role</h4>
            <p class="card-subtitle text-muted small mb-0 mt-2">
                This tool is to maintain users and specific roles within your institutions or expeditions as validators or forum moderators.<br>
                This section is for adding new users to roles.
                <a data-bs-toggle="collapse" href="#collapseInstructions" aria-expanded="false" aria-controls="collapseInstructions">Click here for instructions</a>.
            </p>
        </div>
        <div class="card-body">
            <div class="collapse" id="collapseInstructions">
                <div class="card card-body">
                    <p>
                        To add a user to a new role:
                    </p>
                    <ol>
                        <li>Select the role type (validator or forum moderator)</li>
                        <li>Select the role level; Is this for the whole institution or just at an expedition level?</li>
                        <li>Select the specific institution or expedition for the role</li>
                        <li>
                            Enter the user's name.<br>
                            The username field will search available users and display results as you type. Once the desired name
                            is displayed, select the name.
                        </li>
                        <li>Click the Save button.</li>
                    </ol>
                    <p>
                        Please note: If a user has an institution-level role, they cannot have an expedition-level role of the
                        same type as the institution-level role covers all expeditions.
                    </p>
                </div>
            </div>
            <g:form controller="admin" action="addUserRole" method="POST">

                <div class="row g-3">
                    <div class="col-md-6 form-group required">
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
                    <div class="col-12">
                        <input type="submit" class="save btn btn-sm btn-primary" id="addButton"
                                   value="${message(code: 'default.button.add.label', default: 'Add Role to user')}"/>

                    </div>
                </div>
            </g:form>
        </div>
    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Maintain User Roles</h4>
            <p class="card-subtitle text-muted small mb-0 mt-2">
                This section allows Institution Administrators to manage the existing user roles within their institutions
                and expeditions. You can filter the roles by institution, expedition and/or by user.<br />
                <a data-bs-toggle="collapse" href="#collapseInformation" aria-expanded="false" aria-controls="collapseInformation">Click here for more information</a>.
            </p>
        </div>
        <div class="card-body">
            <div class="collapse" id="collapseInformation">
                <div class="card card-body">
                    <ul>
                        <li><b>Filter by institution:</b> Select the institution to filter the roles by that institution.</li>
                        <li><b>Filter by expedition:</b> Type in a search term to search all expedition names within your
                        institutions that contain that term.</li>
                        <li><b>Filter by user:</b> Enter the user's name into the search field and potential results will be
                        displayed. Select the required user to filter roles for that particular user.</li>
                        <li>Click the Apply button to execute the filter criteria or the Reset button to reset all filters.</li>
                        <li>You can filter by one or more of these filters. Select/enter each filter and click the Apply button.</li>
                        <li><b>Note:</b> the number next to user's names is their internal DigiVol ID. This is to assist with identifying
                        between multiple users with the same name. You can obtain their ID from the URL in their user profile.</li>
                    </ul>
                </div>
            </div>

            <div class="row g-2">
                <div class="col-12">
                    <g:select class="form-select" name="institution" id="institution" from="${institutionList}"
                              optionKey="id"
                              value="${params?.institution}" noSelection="['':'- Filter by Institution -']" />
                </div>
                <div class="col-md-5">
                    <label class="visually-hidden" for="searchbox">Filter by expedition</label>
                    <g:set var="displayProjectFilter" value="${params.q ? URLDecoder.decode(params.q as String, "UTF-8") : ''}"/>
                    <input type="text" id="searchbox" class="form-control" value="${displayProjectFilter}" placeholder="Filter by Expedition..." autocomplete="off"/>
                    <input type="hidden" id="filter-expeditionId" name="filterExpeditionId" value="${params.expeditionId}"/>
                    <i id="ajax-filter-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                </div>
                <div class="col-md-5">
                    <input type="text" id="user-searchbox" class="form-control" value="${displayUserFilter}" placeholder="Filter by User..." autocomplete="off"/>
                    <label class="visually-hidden" for="user-searchbox">Filter by User</label>
                    <input id="filter-userId" name="filterUserId" type="hidden" value="${filterUserId}"/>
                    <i id="ajax-filter-spinner" class="bi bi-gear-fill icon-spin d-none" aria-hidden="true"></i>
                </div>
                <div class="col-md-2 text-end">
                    <button type="button" class="btn btn-sm btn-secondary" id="apply-filter">Apply</button>
                    <a class="btn btn-sm btn-outline-secondary"
                       href="${createLink(controller: 'admin', action: 'manageUserRoles')}">Reset</a>
                </div>
            </div>
            <div class="row mb-2">
                <div class="col-12" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: userRoleTotalCount ?: 0, format: '###,###')} User roles found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <th style="width: 12%; text-wrap: none !important;"><span><g:message code="admin.user.role.name.label" default="Name" /></span></th>
                            <th><span><g:message code="admin.user.role.role.label" default="Role" /></span></th>
                            <th><span><g:message code="admin.user.role.level.label" default="Role Level" /></span></th>
                            <th style="width: 45%;"><span><g:message code="admin.user.role.level.name.label" default="Institution/Expedition" /></span></th>
                            <th style="width: 12%; text-wrap: none !important;"><span><g:message code="admin.user.role.createdby.label" default="Added By" /></span></th>
                            <th style="width: 12%; text-wrap: none !important;"><span><g:message code="admin.user.role.dateadded.label" default="Date Added" /></span></th>
                            <th><span class="visually-hidden">Actions</span></th>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${userRoleList}" var="userRole" status="i">
                            <tr id="userRole_${userRole.id}">

                                <td class="role-user" style="white-space: nowrap;">${userRole.user?.displayName} <span style="color: #bbbbbb;">(${userRole.user?.id})</span></td>
                                <td class="role-name"><g:if test="${userRole.role.name == BVPRole.FORUM_MODERATOR}">Forum Moderator</g:if><g:else>Validator</g:else></td>
                                <td class="role-level"><g:if test="${userRole.project}">Expedition</g:if><g:else>Institution</g:else></td>
                                <td class="role-level-name">
                                    <g:if test="${userRole.project}">
                                        <g:link controller="project" action="editGeneralSettings" id="${userRole.project.id}">${userRole.project.name}</g:link>
                                    </g:if>
                                    <g:elseif test="${userRole.institution}">
                                        <g:link controller="institutionAdmin" action="edit" id="${userRole.institution.id}">${userRole.institution.name}</g:link>
                                    </g:elseif>
                                </td>
                                <td style="white-space: nowrap;">${userRole.createdBy?.displayName}</td>
                                <td style="white-space: nowrap;"><g:formatDate format="yyyy-MM-dd HH:mm" date="${userRole.dateCreated}"/></td>
                                <td>
                                    <button class="btn btn-sm btn-danger deleteRole"
                                            userRoleId="${userRole.id}" aria-label="Delete Role from User">
                                        <i class="bi bi-x-lg" title="Delete Role from User" aria-hidden="true"></i>
                                    </button>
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
</div>

<asset:javascript src="bvp-select.js" asset-defer="" />
<script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>
<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script type="text/javascript"  asset-defer="">
$(function($) {
    const USER_API = "${createLink(controller: 'user', action: 'listUsersForJson')}";
    const PROJECT_API = "${createLink(controller: 'project', action: 'listProjectsForJson')}";
    const PAGE_PARAMS = ['institution', 'userid', 'q', 'projectId', 'userRoleId'];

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
            userid: $('#filter-userId').val()
        }
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, updateParams);
    });

});
</asset:script>
</body>
</html>