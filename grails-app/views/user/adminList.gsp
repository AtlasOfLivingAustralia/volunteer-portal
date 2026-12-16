<%@ page import="au.org.ala.volunteer.Institution" %>
<%@ page import="au.org.ala.volunteer.LabelColour" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'user.admin.label', default: 'User')}"/>
    <title><g:message code="default.list.label" args="[entityName]"/></title>

    <style>
        .label-button {
            cursor: pointer;
            /*font-size: 1.2em;*/
        }
    </style>
</head>

<body class="admin">

<cl:headerContent title="${message(code: 'default.users.admin.label', default: 'Manage Users')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]

    %>


</cl:headerContent>

<div class="container">
    <div class="card">
        <div class="card-body">
            <div class="row g-2">
                <div class="col-md-6">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Users" placeholder="Search users..." />
                </div>
                <div class="col-md-3">
                    <g:select class="form-select labelFilter" name="labelFilter" from="${userLabels}"
                              optionKey="id"
                              optionValue="value"
                              value="${params?.labelFilter}"
                              noSelection="['':'- Filter by Tag -']" />
                </div>
                <div class="col-md-2">
                    <g:select class="form-select scoreFilter" name="scoreFilter"
                              value="${params?.scoreFilter}"
                              from="${['withScore': 'With transcription score', 'noScore': 'No transcription score']}"
                              optionKey="key" optionValue="value"
                              noSelection="['':'All users']" />
                </div>
                <div class="col-md-1 text-end">
                    <a class="btn btn-sm btn-outline-secondary"
                        href="${createLink(controller: 'user', action: 'adminList')}">Reset</a>
                </div>
            </div>

            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: userInstanceTotal ?: 0, format: '###,###')} ${entityName}s found</web:badge>
                </div>
            </div>

            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="lastName"
                                              title="${message(code: 'user.lastName.label', default: 'Last Name')}"
                                              params="${params}"/>
                            <g:sortableColumn property="firstName"
                                              title="${message(code: 'user.firstName.label', default: 'First Name')}"
                                              params="${params}"/>
                            <th>${message(code: 'user.tag.label', default: 'Labels')}</th>
%{--                            <g:sortableColumn property="labels"--}%
%{--                                              title="${message(code: 'user.tag.label', default: 'Labels')}"--}%
%{--                                              params="${params}"/>--}%
                            <g:sortableColumn style="text-align: center" property="transcribedCount"
                                              title="${message(code: 'user.recordsTranscribedCount.label', default: 'Tasks completed')}"
                                              params="${params}"/>
                            <g:sortableColumn style="text-align: center" property="validatedCount"
                                              title="${message(code: 'user.transcribedValidatedCount.label', default: 'Tasks validated')}"
                                              params="${params}"/>
                            <g:sortableColumn style="text-align: center" property="created"
                                              title="${message(code: 'user.created.label', default: 'A volunteer since')}"
                                              params="${params}"/>
                            <th><span class="visually-hidden">Actions</span></th>
                        </tr>

                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${userInstanceList}" status="i" var="userInstance">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}">


                                <td>${fieldValue(bean: userInstance, field: "lastName")}</td>

                                <td>${fieldValue(bean: userInstance, field: "firstName")}</td>

                                <td>
                                    <g:each in="${userInstance.labels}" var="l">
                                        <g:set var="labelClassName" value="${l.category.labelColour ?: 'base'}"/>
                                        <web:badge badge="${labelClassName}">${l.value}</web:badge>
                                    </g:each>
                                </td>

                                <td class="bold text-center">${fieldValue(bean: userInstance, field: "transcribedCount")}</td>

                                <td class="bold text-center">${userInstance?.validatedCount}</td>

                                <td class="text-center"><g:formatDate format="yyyy-MM-dd" date="${userInstance.created}"/></td>

                                <td class="text-end">
                                    <div class="btn-group btn-group-sm" role="group" aria-label="User Actions">
                                        <a class="btn btn-sm btn-light border doLink" data-href="${createLink(controller: 'user', action: 'edit', id: userInstance.id)}" aria-label="Edit User">
                                            <i class="bi bi-pencil-fill"

                                               title="Edit User" aria-hidden="true"></i>
                                        </a>

                                        <a class="btn btn-sm btn-light border doLink" data-href="${createLink(controller: 'user', action: 'show', id: userInstance.id)}" aria-label="Display Notebook for User">
                                            <i class="bi bi-person-vcard" title="Display Notebook for User" aria-hidden="true"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                    <g:if test="${userInstanceTotal > 20}">
                        <cl:paginate total="${userInstanceTotal ?: 0}" params="${params}"/>
                    </g:if>
                </div>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">
$(function($) {
    const BASE_URL = "${createLink(controller: 'user', action: 'adminList')}";
    const PAGE_PARAMS = ['labelFilter', 'scoreFilter', 'q', 'sort', 'order', 'max', 'offset'];

    $('.doLink').click(function(event) {
        event.stopPropagation(); // Prevent row click event from firing
        var $this = $(this);
        var href = $this.data('href');
        goLink(href);
    });

    function goLink(href) {
        if (href !== undefined) {
            document.location = href;
        }
    }

    $('.labelFilter').change(function() {
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'labelFilter': $(this).val()});
    });

    $('.scoreFilter').change(function() {
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'scoreFilter': $(this).val(), 'offset': null});
    });

    $("#searchbox").keydown(function(e) {
        if (e.keyCode === 13) {
            // doSearch();
            bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
        }
    });
});
</asset:script>
</body>
</html>
