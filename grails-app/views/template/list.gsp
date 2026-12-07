<%@ page import="au.org.ala.volunteer.Template" %>
<%@ page import="au.org.ala.volunteer.Institution" %>

<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'template.label', default: 'Template')}"/>

    <title><g:message code="default.list.label" args="[entityName]"/></title>
    <style type="text/css">

    table.bvp-expeditions thead th {
        text-align: left;
    }

    </style>
</head>

<body class="admin">
<div class="container">
    <cl:headerContent title="${message(code: 'template.manage.label', default: "Manage Templates")}" selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'admin', action: 'index'), label: 'Administration']
            ]
        %>
        <div>
            <a href="${createLink(action: 'create')}" class="btn btn-primary">
                <i class="bi bi-plus-lg" aria-hidden="true"></i> Create new template
            </a>
        </div>
    </cl:headerContent>

    <div class="card">
        <div class="card-body">
            <p>
                This tool allows Administrators to manage the templates for transcriptions in expeditions. <br/>
                <a data-bs-toggle="collapse" href="#collapseInformation" aria-expanded="false"
                   aria-controls="collapseInformation">Click here for more information</a>.
            </p>
            <div class="collapse" id="collapseInformation">
                <div class="card card-body text-muted">
                    <h5>Global Templates:</h5>
                    <p>Global Templates (marked with the <i class="bi bi-globe" title="Global Template" role="img" aria-label="Global Template"></i> icon) are read-only
                    templates available to all expeditions.</p>

                    <h5>Editing:</h5>
                    <p>
                        Editing is restricted to only those templates that are assigned to expeditions for your institution(s)
                        or templates that are not yet assigned to an expedition. All other templates are viewable and may be
                        cloned for your own institutions/expeditions.
                    </p>
                    <p>
                        To view templates that are not yet assigned to an expedition, select 'View all institutions' and filter by
                        'Unassigned templates'.
                    </p>

                    <h5>Clone Template:</h5>
                    <p>
                        When cloning a template, it will be created unassigned to any expeditions. To find your newly
                        cloned template, select 'View ALL Institutions' in the institution filter and 'Unassigned templates'
                        in the status filter.
                    </p>
                <cl:ifSiteAdmin>
                    <h5>Deleting:</h5>
                    <p>
                        Deleting is only available when the template is not assigned to an expedition. Please be aware
                        that this action is final and not reversable.
                    </p>
                </cl:ifSiteAdmin>

                </div>
            </div>
        </div>
    </div>
    <div class="card">
        <div class="card-body">
            <div class="row g-2">
                <div class="col-md-6">
                    <g:select class="form-select" name="institution" id="institution" from="${Institution.listApproved(sort: 'name', order: 'asc')}"
                              optionKey="id"
                              value="${params?.institution}" noSelection="['all':'- View ALL Institutions -']" />
                </div>
                <div class="col-md-6">
                    <label class="visually-hidden" for="searchbox">Search templates</label>
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Templates" placeholder="Filter by template name ..." />
                </div>
            </div>
            <div class="row g-2" style="margin-top: 8px;">
                <div class="col-md-6">
                    <g:select class="form-select" name="viewName" id="viewName" from="${viewFilter}"
                              value="${params?.viewName}" noSelection="['':'- View ALL views -']" />
                </div>
                <div class="col-md-4">
                    <g:select class="form-select" name="status" id="status" from="${statusFilter}"
                        optionKey="key" optionValue="value"
                              value="${params?.status}" noSelection="['':'- View ALL templates -']" />
                </div>
                <div class="col-md-2 text-end">
                    <button type="button" class="btn btn-sm btn-secondary" id="apply-filter">Apply</button>
                    <a class="btn btn-sm btn-outline-secondary"
                       href="${createLink(controller: 'template', action: 'list')}">Reset</a>
                </div>
            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: templateInstanceTotal ?: 0, format: '###,###')} Templates found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top admin-table">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="name"
                                              title="${message(code: 'template.name.label', default: 'Name')}"
                                              params="${params}"/>
                            <th class="text-center">Status</th>
                            <g:sortableColumn property="author"
                                              title="${message(code: 'template.author.label', default: 'Author')}"
                                              params="${params}"/>
                            <g:sortableColumn property="viewName"
                                              title="${message(code: 'template.viewName.label', default: 'View Name')}"
                                              params="${params}"/>
                            <th><span class="visually-hidden">Actions</span></th>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${templateInstanceList}" status="i" var="templateListItem">
                            <g:set var="templateInstance" value="${templateListItem.template}" />
                            <tr class="${(i % 2) == 0 ? 'odd' : 'even'}" templateId="${templateInstance.id}"
                                templateName="${templateInstance.name}">

                                <td>
                                    ${fieldValue(bean: templateInstance, field: "name")}&nbsp;
                                    <cl:ifSiteAdmin><span style="color: #bbbbbb">(${templateListItem.projectCount} Projects)</span></cl:ifSiteAdmin>
                                </td>
                                <td class="text-center"><span>
                                <g:if test="${templateInstance.isGlobal}">
                                    <web:badge badge="global" class="me-1"><i class="bi bi-globe me-1" title="Global Template" aria-hidden="true"></i>Global</web:badge>
                                </g:if>
                                <g:if test="${templateInstance.isHidden}">
                                    <web:badge badge="neutral" class="me-1"><i class="bi bi-eye-slash-fill me-1" title="Hidden; only visible to Site Admins" aria-hidden="true"></i>Hidden</web:badge>
                                </g:if>
                                <g:if test="${templateInstance.projects?.size() == 0}">
                                    <web:badge badge="unassigned" class="border border-danger me-1">Unassigned</web:badge>
                                </g:if>
                                </td>
                                <td style="white-space: nowrap;">${cl.displayNameForUserId(id: templateInstance.author)}</td>
                                <td>${fieldValue(bean: templateInstance, field: "viewName")}</td>

                                <td class="text-end" style="white-space: nowrap;">
                                    <div class="btn-group btn-group-sm" role="group" aria-label="Template Actions">
                            <g:if test="${Template.DISABLED_VIEWS.contains(templateInstance.viewName)}">
                                        <button class="btn btn-sm btn-light border" alt="Clone" title="Templates using disabled views cannot be cloned" disabled aria-label="Templates using disabled views cannot be cloned"><i class="bi bi-copy" aria-hidden="true"></i></button>
                            </g:if>
                            <g:else>
                                        <a class="btn btn-sm btn-light border btnCloneTemplate" alt="Clone" title="Clone Template" aria-label="Clone Template"><i class="bi bi-copy" aria-hidden="true"></i></a>
                            </g:else>
                            <g:if test="${templateListItem.canEdit}">
                                        <a class="btn btn-sm btn-light border" alt="Edit" title="Edit"
                                           href="${createLink(controller: 'template', action: 'edit', id: templateInstance.id)}" aria-label="Edit">
                                            <i class="bi bi-pencil-fill" aria-hidden="true"></i>
                                        </a>
                            </g:if>
                            <g:else>
                                        <button class="btn btn-sm btn-light border" alt="Edit" title="You cannot edit this template" disabled aria-label="You cannot edit this template"><i class="bi bi-pencil-fill" aria-hidden="true"></i></button>
                            </g:else>
                                        <a class="btn btn-sm btn-light border" alt="Preview Template" title="Preview Template"
                                           href="${createLink(controller: 'template', action: 'preview', id: templateInstance.id)}" target="_blank" aria-label="Preview Template">
                                            <i class="bi bi-tv" aria-hidden="true"></i>
                                        </a>
                            <cl:ifSiteAdmin>
                            <g:if test="${templateListItem.canEdit && templateInstance.projects?.size() == 0}">
                                        <a class="btn btn-sm btn-danger btnDeleteTemplate" data-link-count="${templateInstance.projects?.size()}" alt="Delete" title="Delete" aria-label="Delete"><i class="bi bi-x-lg" aria-hidden="true"></i></a>
                            </g:if>
                            <g:else>
                                        <button class="btn btn-sm btn-danger" alt="Delete" title="You cannot delete this template" disabled aria-label="You cannot delete this template"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                            </g:else>
                            </cl:ifSiteAdmin>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </div>

                <cl:paginate total="${templateInstanceTotal}" params="${params}"/>

            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">
    $(function() {
        const BASE_URL = "${createLink(controller: 'template', action: 'list')}";
        const PAGE_PARAMS = ['institution', 'q', 'viewName', 'status', 'sort', 'order'];

        $(".btnDeleteTemplate").click(function(e) {
            e.preventDefault();
            const templateId = $(this).parents("[templateId]").attr("templateId");
            const templateName = $(this).parents("[templateName]").attr("templateName");
            let linkCount = $(this).data('link-count');
            if (linkCount === null || linkCount === undefined) linkCount = 0;
            if (templateId) {
                let linkMsg = "";
                if (linkCount > 0) linkMsg = "<br />There are <b>" + linkCount + "</b> expeditions linked to this template.";
                let confirmMsg = "Are you sure you wish to delete template " + templateName + "? " + linkMsg
                bvp.confirm(confirmMsg, function() {
                    let url = "${createLink(controller: 'template', action: 'delete')}/" + templateId;
                    window.location = bvp.getNewLink(url, window.location.search, PAGE_PARAMS);
                });
            }
        });

        $(".btnCloneTemplate").click(function(e) {
            e.preventDefault();
            const oldTemplateId = $(this).parents("[templateId]").attr("templateId");
            const oldTemplateName = $(this).parents("[templateName]").attr("templateName");

            if (oldTemplateId && oldTemplateName) {
                bvp.showModal({
                    url:"${createLink(action: 'cloneTemplateFragment')}?sourceTemplateId=" + oldTemplateId,
                    title:"Clone template '" + oldTemplateName + "'"
                });
            }
        });

        $("#searchbox").keydown(function(e) {
            if (e.keyCode === 13) {
                bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
            }
        });

        $('#institution').change(function() {
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'institution': $(this).val()});
        });

        $('#viewName').change(function() {
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'viewName': $(this).val()});
        });

        $('#status').change(function() {
            window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'status': $(this).val()});
        });

        $('#apply-filter').click(function(e) {
            bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
        });

    });

</asset:script>
</body>
</html>
