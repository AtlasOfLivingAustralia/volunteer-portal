<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="institutions">
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <title><cl:pageTitle title="${message(code: 'default.institutions.label', default: 'Manage Institutions')}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.institutions.label', default: 'Manage Institutions')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.institutions.label', default: 'Manage Institutions')}</h1>
            <p class="text-body-secondary mb-0">Manage institutions and their contact details.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <cl:ifSiteAdmin>
                <a href="${createLink(action: 'create')}" class="btn btn-primary">
                    <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>New Institution
                </a>
            </cl:ifSiteAdmin>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>View and manage institutions, including their contact details and active status.</p>
                <p class="mb-0">Site administrators can filter the list by status or search for an institution by name.</p>
            </div>
        </div>
    </div>
    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <cl:ifSiteAdmin>
            <div class="row g-2 mb-2">
                <div class="col-lg-5">
                    <g:select class="form-select statusFilter" name="statusFilter" from="${[[key: 'active', value: 'Active Institutions'], [key: 'inactive', value: 'Inactive Institutions']]}"
                              optionKey="key"
                              optionValue="value"
                              value="${params?.statusFilter}"
                              noSelection="['':'- Filter by Status -']" />
                </div>
                <div class="col-lg-5">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Institutions" placeholder="Filter by Institution..." />
                </div>
                <div class="col-lg-2 d-grid">
                    <a class="btn btn-outline-secondary"
                        href="${createLink(controller: 'institutionAdmin', action: 'index')}">Reset</a>
                </div>
            </div>
            </cl:ifSiteAdmin>
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: institutionInstanceCount ?: 0, format: '###,###')} Institutions found</web:badge>
                </div>
            </div>
        </div>
        <div class="card-body">
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <cl:ifSiteAdmin>
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="name"
                                              title="${message(code: 'institution.name.label', default: 'Name')}"
                                              params="${params}"/>
                            <g:sortableColumn property="isInactive"
                                              title="${message(code: 'institution.status.label', default: 'Status')}"
                                              params="${params}"/>
                            <g:sortableColumn property="contactName"
                                              title="${message(code: 'institution.contactName.label', default: 'Contact Name')}"
                                              params="${params}"/>
                            <g:sortableColumn property="contactEmail"
                                              title="${message(code: 'institution.contactEmail.label', default: 'Contact Email')}"
                                              params="${params}"/>
                            <g:sortableColumn property="dateCreated"
                                              title="${message(code: 'institution.dateCreated.label', default: 'Date Created')}"
                                              params="${params}"/>
                            <th><span class="visually-hidden">Actions</span></th>
                        </tr>
                        </cl:ifSiteAdmin>
                        <cl:ifNotSiteAdmin>
                            <tr class="fs-7 text-uppercase text-muted border-bottom">
                                <th>${message(code: 'institution.name.label', default: 'Name')}</th>
                                <th>${message(code: 'institution.status.label', default: 'Status')}</th>
                                <th>${message(code: 'institution.contactName.label', default: 'Contact Name')}</th>
                                <th>${message(code: 'institution.contactEmail.label', default: 'Contact Email')}</th>
                                <th>${message(code: 'institution.dateCreated.label', default: 'Date Created')}</th>
                                <th><span class="visually-hidden">Actions</span></th>
                            </tr>
                        </cl:ifNotSiteAdmin>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${institutionInstanceList}" status="i" var="institutionInstance">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}">

                                <td width="35%"><g:link action="edit"
                                            id="${institutionInstance.id}">${fieldValue(bean: institutionInstance, field: "name")}</g:link>
                                </td>

                                <td class="text-nowrap">
                                    <g:if test="${institutionInstance.isInactive}">
                                        <web:badge badge="inactive">Inactive</web:badge>
                                    </g:if>
                                    <g:else>
                                        <web:badge badge="success">Active</web:badge>
                                    </g:else>
                                </td>

                                <td>${fieldValue(bean: institutionInstance, field: "contactName")}</td>

                                <td>${fieldValue(bean: institutionInstance, field: "contactEmail")}</td>

                                <td><g:formatDate format="yyyy-MM-dd" date="${institutionInstance.dateCreated}"/></td>

                                <td class="text-end">
                                    <g:form url="[action: 'delete', id: institutionInstance.id]" id="delete-${institutionInstance.id}" method="DELETE">

                                        <div class="btn-group btn-group-sm" role="group">
                                        <a class="btn btn-sm btn-light border"
                                            title="View institution home page"
                                           href="${createLink(controller: 'institution', action: 'index', id: institutionInstance.id)}" aria-label="View institution home page"><i
                                                class="bi bi-house-fill" aria-hidden="true"></i></a>
                                        <cl:ifSiteAdmin>
                                            <g:if test="${institutionInstance.getProjectCount() == 0}">
                                                <a class="btn btn-sm btn-danger delete-institution" alt="Delete" title="Delete" aria-label="Delete"><i class="bi bi-x-lg" aria-hidden="true"></i></a>
                                            </g:if>
                                            <g:else>
                                                <button class="btn btn-sm btn-danger delete-institution" alt="Delete" title="You cannot delete an institution that has projects." disabled aria-label="You cannot delete an institution that has projects.">
                                                    <i class="bi bi-x-lg" aria-hidden="true"></i>
                                                </button>
                                            </g:else>
                                        </cl:ifSiteAdmin>
                                        </div>
                                    </g:form>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                    <g:if test="${institutionInstanceCount > 20}">
                        <cl:paginate total="${institutionInstanceCount ?: 0}" params="${params}"/>
                    </g:if>
                </div>
            </div>
        </div>
    </div>
</div>

<div id="quick-create-modal" class="modal fade">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>

                <h3>Quick Create Institution</h3>
            </div>

            <div class="modal-body">
                <form id="quick-create-form" action="${createLink(controller: 'institutionAdmin', action: 'quickCreate')}"
                      method="POST">
                    <select name="cid" id="cid" class="form-select">
                    </select>
                </form>
            </div>

            <div class="modal-footer">
                <a href="#" class="btn btn-secondary" data-bs-dismiss="modal">Close</a>
                <a href="#" class="btn btn-primary" id="quick-create-button">Create Institution</a>
            </div>
        </div>
    </div>
</div>
<asset:script type="text/javascript">
    $(function($) {
        const BASE_URL = "${createLink(controller: 'institutionAdmin', action: 'index')}";
        const PAGE_PARAMS = ['statusFilter', 'q'];
        const api = "${createLink(controller: 'ajax', action: 'availableCollectoryProviders')}";

        $('#quick-create-modal').on('shown.bs.modal', function (e) {
            loadQuickCreateData();
        });

        $('#quick-create-button').click(function (e) {
            $('#quick-create-form').submit();
        });

        function loadQuickCreateData() {
            removeOptions(document.getElementById("cid"));
            $('#quick-create-button').button('loading');
            $.getJSON(api, function(data) {
                var cid = document.getElementById('cid')
                var i;
                for (i = 0; i < data.length; ++i) {
                       var o = new Option(data[i].name,data[i].id);
                       o.innerHTML = data[i].name; // required for IE 8
                       cid.appendChild(o);
                }
                $('#quick-create-button').button('reset');
            });
        };

        function removeOptions(selectbox) {
            var i;
            for(i=selectbox.options.length-1;i>=0;i--)
            {
                selectbox.remove(i);
            }
        }

        $('.delete-institution').on('click', function(e) {
            e.preventDefault();
            const self = this;
            bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: [entityName])}', function() {
                $(self).closest('form').submit();
            });
        });

        $('.statusFilter').change(function() {
            // doSearch();
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {statusFilter: $('.statusFilter').val()});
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
