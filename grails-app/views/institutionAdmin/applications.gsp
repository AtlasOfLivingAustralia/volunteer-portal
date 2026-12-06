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

<cl:headerContent title="${message(code: 'default.institutions.label', default: 'Manage Institution Applications')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]

    %>

    <cl:ifSiteAdmin>
        <div class="dropdown">
            <a class="btn btn-secondary dropdown-toggle" id="applicationDropdownMenu" aria-expanded="false" data-bs-toggle="dropdown" href="#">
                <i class="bi bi-gear-fill" aria-hidden="true"></i> Tools
            </a>
            <ul class="dropdown-menu" aria-labelledby="applicationDropdownMenu">
                <li>
                    <a href="${createLink(action: "create")}" class="dropdown-item"><i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add Institution</a>
                </li>
                <li class="divider"></li>
                <li>
                    <a href="${createLink(action: "index")}" class="dropdown-item"><i class="bi bi-building" aria-hidden="true"></i>&nbsp;Manage Institutions</a>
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
                            <th/>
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
