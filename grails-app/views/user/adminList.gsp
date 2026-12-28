<%@ page import="au.org.ala.volunteer.Institution" %>
<%@ page import="au.org.ala.volunteer.LabelColour" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="users">
    <g:set var="entityName" value="${message(code: 'user.admin.label', default: 'User')}"/>
    <title><cl:pageTitle title="${message(code: 'default.users.admin.label', default: 'Manage Users')}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.users.admin.label', default: 'Manage Users')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.users.admin.label', default: 'Manage Users')}</h1>
            <p class="text-body-secondary mb-0">Search DigiVol users and review their volunteer activity and labels.</p>
        </div>
        <button type="button" class="btn btn-outline-secondary"
                data-bs-toggle="collapse" data-bs-target="#aboutPage"
                aria-expanded="false" aria-controls="aboutPage">
            <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
        </button>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Search by user name or email, filter by label, or show users with or without a transcription score. Last visit updates when activity expires.</p>
                <p class="mb-0">Select a user's name to edit their details or open their notebook. Column headings can be used to sort the list.</p>
            </div>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row mb-2 g-2">
                <div class="col-lg-5">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Users" placeholder="Search users..." />
                </div>
                <div class="col-lg-3">
                    <g:select class="form-select labelFilter" name="labelFilter" from="${userLabels}"
                              optionKey="id"
                              optionValue="value"
                              value="${params?.labelFilter}"
                              noSelection="['':'- Filter by Tag -']" />
                </div>
                <div class="col-lg-3">
                    <g:select class="form-select scoreFilter" name="scoreFilter"
                              value="${params?.scoreFilter}"
                              from="${['withScore': 'With transcription score', 'noScore': 'No transcription score']}"
                              optionKey="key" optionValue="value"
                              noSelection="['':'All users']" />
                </div>
                <div class="col-lg-1 d-grid">
                    <a class="btn btn-outline-secondary"
                        href="${createLink(controller: 'user', action: 'adminList')}">Reset</a>
                </div>
            </div>
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: userInstanceTotal ?: 0, format: '###,###')} ${entityName}s found</web:badge>
                </div>
            </div>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover align-middle border-top mb-3 dv-table" style="width: 100%; min-width: 1250px; table-layout: fixed;">
                    <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-body-secondary">
                        <g:sortableColumn property="lastName" title="${message(code: 'user.lastName.label', default: 'Last Name')}" params="${params}" scope="col" style="width: 20%;"/>
                        <g:sortableColumn property="firstName" title="${message(code: 'user.firstName.label', default: 'First Name')}" params="${params}" scope="col" style="width: 20%;"/>
                        <th scope="col" style="width: 10%;">${message(code: 'user.tag.label', default: 'Labels')}</th>
                        <g:sortableColumn property="transcribedCount" title="${message(code: 'user.recordsTranscribedCount.label', default: 'Tasks completed')}" params="${params}" scope="col" style="text-align: center; width: 10%;"/>
                        <g:sortableColumn property="validatedCount" title="${message(code: 'user.transcribedValidatedCount.label', default: 'Tasks validated')}" params="${params}" scope="col" style="text-align: center; width: 10%;"/>
                        <g:sortableColumn property="created" title="${message(code: 'user.created.label', default: 'A volunteer since')}" params="${params}" scope="col" style="text-align: center; width: 10%;"/>
                        <g:sortableColumn property="lastVisit" title="${message(code: 'user.lastVisit.label', default: 'Last visit')}" params="${params}" scope="col" style="text-align: center; width: 10%;"/>
                        <th scope="col" class="text-end" style="width: 10%;"><span class="visually-hidden">Actions</span></th>
                    </tr>
                    </thead>
                    <tbody class="fs-7">
                    <g:each in="${userInstanceList}" var="userInstance">
                        <tr>
                            <td class="text-truncate">${fieldValue(bean: userInstance, field: "lastName")}</td>
                            <td class="text-truncate">${fieldValue(bean: userInstance, field: "firstName")}</td>
                            <td>
                                <g:each in="${userInstance.labels}" var="l">
                                    <g:set var="labelClassName" value="${l.category.labelColour ?: 'base'}"/>
                                    <web:badge badge="${labelClassName}">${l.value}</web:badge>
                                </g:each>
                            </td>
                            <td class="text-center tnum">${fieldValue(bean: userInstance, field: "transcribedCount")}</td>
                            <td class="text-center tnum">${userInstance?.validatedCount}</td>
                            <td class="text-center text-nowrap"><g:formatDate format="yyyy-MM-dd" date="${userInstance.created}"/></td>
                            <td class="text-center text-nowrap"><g:if test="${userInstance.lastVisit}"><g:formatDate format="yyyy-MM-dd HH:mm" date="${userInstance.lastVisit}"/></g:if></td>
                            <td class="text-end">
                                <div class="btn-group btn-group-sm" role="group" aria-label="User Actions">
                                    <a class="btn btn-sm btn-light border doLink" data-href="${createLink(controller: 'user', action: 'edit', id: userInstance.id)}" aria-label="Edit User">
                                        <i class="bi bi-pencil-fill" title="Edit User" aria-hidden="true"></i>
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
