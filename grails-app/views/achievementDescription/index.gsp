<%@ page import="au.org.ala.volunteer.DateConstants; au.org.ala.volunteer.AchievementDescription" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'achievementDescription.label', default: 'Badge')}"/>
    <title><g:message code="default.list.label" args="[entityName]"/></title>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.achievementDescription.label', default: 'Manage Badges')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]

    %>

    <a class="btn btn-primary" href="${createLink(action: "create")}">
        <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add Badge
    </a>
</cl:headerContent>
<div class="container" role="main">
    <div class="card">
        <div class="card-body">
            <div class="row mb-2">
                <div class="form-group">
                    <label for="filter" class="visually-hidden">Sort by status</label>
                    <select name="filter" id="filter" class="form-select" onchange="window.location.href=this.value">
                        <option value="${createLink(action: 'index', params: [filter: 'all'])}" ${params.filter == 'all' ? 'selected' : ''}>All</option>
                        <option value="${createLink(action: 'index', params: [filter: 'enabled'])}" ${params.filter == 'enabled' ? 'selected' : ''}>Enabled</option>
                        <option value="${createLink(action: 'index', params: [filter: 'disabled'])}" ${params.filter == 'disabled' ? 'selected' : ''}>Disabled</option>
                    </select>
                </div>
            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: achievementDescriptionInstanceList.size() ?: 0, format: '###,###')} Achievements found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="name" mapping="achievementDescription"
                                              title="${message(code: 'achievementDescription.name.label', default: 'Name')}"/>

                            <g:sortableColumn property="type" mapping="achievementDescription"
                                              title="${message(code: 'achievementDescription.type.label', default: 'Type')}"/>

                            <g:sortableColumn width="10%" property="enabled" mapping="achievementDescription"
                                              title="${message(code: 'achievementDescription.enabled.label', default: 'Status')}"/>

                            <g:sortableColumn width="15%" property="badge" mapping="achievementDescription"
                                              title="${message(code: 'achievementDescription.badge.label', default: 'Icon')}"/>

                            <g:sortableColumn width="15%" property="dateCreated" mapping="achievementDescription"
                                              title="${message(code: 'achievementDescription.dateCreated.label', default: 'Date Created')}"/>

                            <th><span class="visually-hidden">Actions</span></th>

                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${achievementDescriptionInstanceList}" status="i" var="achievementDescriptionInstance">
                            <tr>
                                <td style="vertical-align: middle;">
                                    <h4><g:link action="edit"
                                                id="${achievementDescriptionInstance.id}">${fieldValue(bean: achievementDescriptionInstance, field: "name")}</g:link></h4>

                                    <div>
                                        <p class="small text-muted">${fieldValue(bean: achievementDescriptionInstance, field: "description")}</p>
                                    </div>
                                </td>

                                <td class="text-monospace small align-middle">
                                    <web:badge badge="neutral">
                                        <g:message code="achievementDescription.type.${achievementDescriptionInstance.type}" default="${achievementDescriptionInstance.type}"/>
                                    </web:badge>
                                </td>

                                <td class="align-middle text-center enabled-status" style="vertical-align: middle;">
                                    <web:badge badge="${achievementDescriptionInstance.enabled ? 'success' : 'inactive'}">
                                        ${achievementDescriptionInstance.enabled ? 'Enabled' : 'Disabled'}
                                    </web:badge>
                                </td>

                                <td>
                                    <img src="${cl.achievementBadgeUrl(achievement: achievementDescriptionInstance)}" width="40px"
                                         alt="${fieldValue(bean: achievementDescriptionInstance, field: "name")}"/>
                                </td>

                                <td style="vertical-align: middle;"><g:formatDate
                                        date="${achievementDescriptionInstance.dateCreated}" format="${DateConstants.DATE_FORMAT_SHORT}"/></td>

                                <td class="align-middle text-end">
                                    <div class="btn-group btn-group-sm" role="group">
                                        <button type="button" class="btn btn-light border toggle-enabled" data-id="${achievementDescriptionInstance.id}" data-enabled="${achievementDescriptionInstance.enabled}" aria-label="${achievementDescriptionInstance.enabled ? 'Disable achievement' : 'Enable achievement'}">
                                            <g:if test="${achievementDescriptionInstance.enabled}">
                                                <i class="bi bi-toggle-on" aria-hidden="true"></i>
                                            </g:if>
                                            <g:else>
                                                <i class="bi bi-toggle-off" aria-hidden="true"></i>
                                            </g:else>
                                        </button>
                                        <button type="button" class="btn btn-danger delete-button" data-id="${achievementDescriptionInstance.id}" aria-label="Delete achievement">
                                            <i class="bi bi-x-lg" aria-hidden="true"></i>
                                        </button>
                                    </div>
                                </td>

                            </tr>
                        </g:each>
                        </tbody>
                    </table>

                    <cl:paginate total="${achievementDescriptionInstanceCount ?: 0}"/>

                </div>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript" asset-defer="">
    $(function() {
        $('.toggle-enabled').on('click', function(e) {
            e.preventDefault();
            const button = $(this);
            const id = button.data('id');
            const enabled = button.data('enabled');
            $.ajax({
                type: 'POST',
                headers: {
                    Accept : "application/json"
                },
                url: '${createLink(controller: 'achievementDescription', action: 'enable')}?format=json',
                data: {
                    id: id,
                    enabled: !enabled
                },
                dataType: 'json'
            }).done(function(data) {
                button.data('enabled', !enabled);
                button.find('i').toggleClass('bi-toggle-on bi-toggle-off');
                button.attr('aria-label', enabled ? 'Enable achievement' : 'Disable achievement');
                const statusCell = button.closest('tr').find('.enabled-status');
                changeStatusBadge(button, !enabled);
            }).fail(function(jqXHR, textStatus, errorThrown) {
                bvp.alert("Could not enable badge. Please refresh and try again. If the problem persists, please contact the system administrator.");
                console.log(errorThrown);
            });
        });

        function changeStatusBadge(button, enabled) {
            const statusCell = button.closest('tr').find('.enabled-status');
            let statusBadgeEnabled = '<web:badge badge="success">Enabled</web:badge>';
            let statusBadgeDisabled = '<web:badge badge="danger">Disabled</web:badge>';
            statusCell.html(enabled ? statusBadgeEnabled : statusBadgeDisabled);
        }

        $('.delete-button').on('click', function(e) {
            e.preventDefault();
            const button = $(this);
            const id = button.data('id');
            bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: [entityName])}', function() {
                $.ajax({
                    type: 'DELETE',
                    headers: {
                        Accept : "application/json"
                    },
                    url: '${createLink(controller: 'achievementDescription', action: 'delete')}?format=json',
                    data: {
                        id: id
                    },
                    dataType: 'json'
                }).done(function(data) {
                    location.reload();
                }).fail(function(jqXHR, textStatus, errorThrown) {
                    bvp.alert("Could not delete badge. Please refresh and try again. If the problem persists, please contact the system administrator.");
                    console.log(errorThrown);
                });
            });
        });
    });
</asset:script>

</body>
</html>
