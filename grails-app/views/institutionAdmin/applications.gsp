<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="institutions">
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <title><cl:pageTitle title="Manage Institution Applications"/></title>
</head>

<body>
<cl:adminHeaderContent title="Manage Institution Applications" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'institutionAdmin', action: 'index'), label: message(code: 'default.institutions.label', default: 'Manage Institutions')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">Manage Institution Applications</h1>
            <p class="text-body-secondary mb-0">Review applications to add new institutions to DigiVol.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <a href="${createLink(action: 'create')}" class="btn btn-primary">
                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>New Institution
            </a>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>This page lists institution applications awaiting review.</p>
                <p class="mb-0">Select an institution name to review its details and approve it, or use the delete action to remove an application.</p>
            </div>
        </div>
    </div>
    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: institutionInstanceCount ?: 0, format: '###,###')} Applications found</web:badge>
                </div>
            </div>
        </div>
        <div class="card-body">
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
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
                            <th><span class="visually-hidden">Actions</span></th>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${institutionInstanceList}" status="i" var="institutionInstance">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}">

                                <td width="35%"><g:link action="edit"
                                            id="${institutionInstance.id}">${fieldValue(bean: institutionInstance, field: "name")}</g:link>
                                </td>

                                <td>${fieldValue(bean: institutionInstance, field: "contactName")}</td>

                                <td>${fieldValue(bean: institutionInstance, field: "contactEmail")}</td>

                                <td><g:formatDate format="yyyy-MM-dd" date="${institutionInstance.dateCreated}"/></td>

                                <td class="text-end">
                                    <g:form url="[action: 'delete', id: institutionInstance.id]" method="DELETE">
                                        <cl:ifSiteAdmin>
                                                <a class="btn btn-sm btn-danger delete-institution" alt="Delete" title="Delete" aria-label="Delete"><i class="bi bi-x-lg" aria-hidden="true"></i></a>
                                        </cl:ifSiteAdmin>
                                    </g:form>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                    <g:if test="${institutionInstanceCount > 20}">
                        <cl:paginate total="${institutionInstanceCount ?: 0}"/>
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
<asset:script>
            $(function($) {
                var api = "${createLink(controller: 'ajax', action: 'availableCollectoryProviders')}";
                $('#quick-create-modal').on('shown.bs.modal', function (e) {
                    loadQuickCreateData();
                })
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
                function removeOptions(selectbox)
                {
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
            });
</asset:script>
</body>
</html>
