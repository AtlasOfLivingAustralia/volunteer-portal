<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <title><g:message code="default.list.label" args="[entityName]"/></title>
</head>

<body class="admin">

<cl:headerContent title="${message(code: 'default.institutions.label', default: 'Manage Institutions')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]

    %>

    <cl:ifSiteAdmin>
        <div class="dropdown">
            <a class="btn btn-secondary dropdown-toggle" id="institutionDropdown" aria-expanded="false" data-bs-toggle="dropdown" href="#">
                <i class="bi bi-gear-fill" aria-hidden="true"></i> Tools
            </a>
            <ul class="dropdown-menu" aria-labelledby="institutionDropdown">
                <li>
                    <a href="${createLink(action: "create")}" class="dropdown-item"><i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add Institution</a>
                </li>
                <li class="divider"></li>
                <li>
                    <a href="${createLink(action: "applications")}" class="dropdown-item"><i class="bi bi-inbox-fill" aria-hidden="true"></i>&nbsp;Manage Applications</a>
                </li>
                <li class="divider"></li>
                <li>
                    <a href="${createLink(action: "apply")}" target="_blank" class="dropdown-item"><i class="bi bi-box-arrow-up-right" aria-hidden="true"></i>&nbsp;Application Form</a>
                </li>
            </ul>
        </div>
    </cl:ifSiteAdmin>
</cl:headerContent>

<div class="container">
    <div class="card">
        <div class="card-body">
            <cl:ifSiteAdmin>
            <div class="row mb-2">
                <div class="col-md-5">
                    <g:select class="form-select statusFilter" name="statusFilter" from="${[[key: 'active', value: 'Active Institutions'], [key: 'inactive', value: 'Inactive Institutions']]}"
                              optionKey="key"
                              optionValue="value"
                              value="${params?.statusFilter}"
                              noSelection="['':'- Filter by Status -']" />
                </div>
                <div class="col-md-5">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Institutions" placeholder="Filter by Institution..." />
                </div>
                <div class="col-md-2 text-end">
                    <a class="btn btn-sm btn-outline-secondary"
                        href="${createLink(controller: 'institutionAdmin', action: 'index')}">Reset</a>
                </div>
            </div>
            </cl:ifSiteAdmin>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <cl:ifSiteAdmin>
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="name"
                                              title="${message(code: 'institution.name.label', default: 'Name')}"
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
                            <th/>
                        </tr>
                        </cl:ifSiteAdmin>
                        <cl:ifNotSiteAdmin>
                            <tr class="fs-7 text-uppercase text-muted border-bottom">
                                <th>${message(code: 'institution.name.label', default: 'Name')}</th>
                                <th>${message(code: 'institution.contactName.label', default: 'Contact Name')}</th>
                                <th>${message(code: 'institution.contactEmail.label', default: 'Contact Email')}</th>
                                <th>${message(code: 'institution.dateCreated.label', default: 'Date Created')}</th>
                            </tr>
                        </cl:ifNotSiteAdmin>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${institutionInstanceList}" status="i" var="institutionInstance">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}">

                                <td width="35%"><g:link action="edit"
                                            id="${institutionInstance.id}">${fieldValue(bean: institutionInstance, field: "name")}</g:link>
                                    <g:if test="${institutionInstance.isInactive}">
                                        <web:badge badge="inactive">Inactive</web:badge>
                                    </g:if>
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
