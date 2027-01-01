<%@ page import="au.org.ala.volunteer.DateConstants; au.org.ala.volunteer.AchievementDescription" %>
<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-admin">
    <meta name="admin-nav" content="expeditions">
    <g:set var="entityName" value="${message(code: 'project.name.label', default: 'Expedition')}"/>
    <title><cl:pageTitle title="${g.message(code:"project.manage.label", default:"Manage Expeditions")}" /></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'project.manage.label', default: 'Manage Expeditions')}" hideTitle="true">
    <!-- Header & Quick Actions -->
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'project.manage.label', default: 'Manage Expeditions')}</h1>
            <p class="text-body-secondary mb-0">Edit, activate, clone, download and archive expeditions.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i data-dc-tpl="19" class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <a href="${createLink(controller: 'project', action: 'create')}" class="btn btn-primary me-0">
                <i class="bi bi-plus-lg me-1"></i> New Expedition
            </a>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>This page lists all expeditions within your institution, with their active and archive status and disk usage. Filter by status or search by expedition name.</p>
                <dl class="row mb-0">
                    <dt class="col-sm-3">Edit</dt>
                    <dd class="col-sm-9">Select the expedition name to open its settings.</dd>
                    <dt class="col-sm-3">Activate or deactivate</dt>
                    <dd class="col-sm-9">Inactive expeditions are hidden from transcribers.</dd>
                    <dt class="col-sm-3">Clone</dt>
                    <dd class="col-sm-9">Copies the expedition's settings to a new, empty expedition.</dd>
                    <dt class="col-sm-3">Download</dt>
                    <dd class="col-sm-9">Creates a zip archive of all the expedition's task images.</dd>
                    <dt class="col-sm-3">Archive</dt>
                    <dd class="col-sm-9 mb-0">Deletes all task images and sets the expedition to inactive and archived. This can't be reversed, so back up your task images first.</dd>
                </dl>
            </div>
        </div>
    </div>

    <cl:ifSiteAdmin>
        <section class="card shadow-sm mb-4 py-0" aria-label="Disk usage">
            <div class="card-body py-3 d-flex flex-wrap align-items-center gap-3">
                <g:set var="diskUsagePercent" value="${(imageStoreStats.total - imageStoreStats.free) * 100.0 / imageStoreStats.total}"/>
                <span class="fw-semibold small"><i class="bi bi-hdd me-2" aria-hidden="true"></i>Local disk <g:formatNumber number="${diskUsagePercent}" type="number" maxFractionDigits="3"/>% full</span>
                <div class="progress flex-grow-1 mb-0" role="progressbar" aria-label="Local disk usage" aria-valuenow="${diskUsagePercent.toPlainString()}" aria-valuemin="0" aria-valuemax="100" style="height: 8px; min-width: 160px;">
                    <div class="progress-bar" style="width: ${diskUsagePercent.toPlainString()}%;"></div>
                </div>
                <span class="small text-body-secondary"><cl:formatFileSize size="${imageStoreStats.usable}"/> free of <cl:formatFileSize size="${imageStoreStats.total}"/>. Images stored in S3 aren’t counted.</span>
            </div>
        </section>
    </cl:ifSiteAdmin>

    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row mb-2 g-2">
                <div class="col-lg-5">
                    <g:select class="form-select institutionFilter" name="institutionFilter" from="${institutionList}"
                              optionKey="id"
                              value="${params?.institutionFilter}" noSelection="['':'- Filter by Institution -']" />
                </div>
                <div class="col-lg-4">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Expeditions" placeholder="Search expeditions..." />
                </div>
                <div class="col-lg-2">
                    <g:select class="form-select statusFilter" name="statusFilter" from="${statusFilterList}"
                              optionKey="key" optionValue="value"
                              value="${params?.statusFilter}" noSelection="['':'- Filter by Status -']" />
                </div>
                <div class="col-lg-1 d-grid">
                    <a href="${createLink(action: 'manage')}" class="btn btn-outline-secondary">Reset</a>
                </div>
            </div>
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: archiveProjectInstanceListSize ?: 0, format: '###,###')} Expeditions found</web:badge>
                </div>
            </div>
        </div>

        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover align-middle border-top mb-3 dv-table" style="width: 100%; min-width: 1100px; table-layout: fixed;">
                    <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-body-secondary">
                        <th scope="col" style="width: 33%;">
                            <cl:sortTableByColumn property="name" title="${message(code: 'project.name.label')}" params="${params}" />
                            <span class="ms-1 fs-8">
                                (<cl:sortTableByColumn property="dateCreated" title="${message(code: 'project.dateCreated.label')}" params="${params}" />)
                            </span>
                        </th>
                        <th scope="col" class="text-center text-no-wrap me-1" style="width: 7%;"><cl:sortTableByColumn property="numTasks" title="${message(code: 'project.numTasks.label')}" params="${params}" /></th>
                        <th scope="col" style="width: 13%;"><cl:sortTableByColumn property="status" title="${message(code: 'project.status.label')}" params="${params}" /></th>
                        <th scope="col" style="width: 22%;">Progress</th>
                        <th scope="col" class="text-end" style="width: 9%;"><cl:sortTableByColumn property="sizeInBytes" title="${message(code: 'project.manage.size.label')}" params="${params}" /></th>
                        <th scope="col" class="text-end" style="width: 16%;"><span class="visually-hidden">Actions</span></th>
                    </tr>
                    </thead>
                    <tbody>
                        <g:each in="${archiveProjectInstanceList}" status="i" var="projectInstance">
                            <tr data-project-id="${projectInstance.project.id}">
                                <!-- Name + metadata stacked -->
                                <td class="ps-3">
                                    <g:link action="edit" class="d-block fw-semibold text-truncate text-decoration-none" id="${projectInstance.project.id}" title="${projectInstance.project.name}">${fieldValue(bean: projectInstance.project, field: "name")}</g:link>
                                    <div class="d-flex fs-8 text-body-secondary text-nowrap tnum mt-1">
                                        <span class="flex-shrink-0">
                                            <span class="fw-mono" title="Expedition ID">${projectInstance.project.id}</span> ·
                                            <span class="fw-mono" title="Date Created"><g:formatDate date="${projectInstance.project.dateCreated}" format="${DateConstants.DATE_FORMAT_SHORT_REV}"/></span>
                                        </span>
                                        <g:if test="${institutionList.size() > 1 && params.institutionFilter == null}">
                                            <span class="flex-shrink-0">&nbsp;·&nbsp;</span>
                                            <span class="fw-mono text-truncate" style="min-width: 0;" title="${projectInstance.project.institution.name}">${projectInstance.project.institution.name}</span>
                                        </g:if>
                                    </div>
                                </td>

                                <td class="text-center text-nowrap small tnum me-1">
                                    ${formatNumber(number: projectInstance.numTasks, type: 'number')}
                                </td>

                                <!-- Status: labelled badges instead of bare icons -->
                                <td>
                                    <div class="d-flex flex-wrap gap-1">
                                        <g:if test="${projectInstance.project.archived}">
                                            <web:badge badge="archived">Archived</web:badge>
                                        </g:if>
                                        <g:if test="${projectInstance.project.inactive}">
                                            <web:badge badge="inactive">Inactive</web:badge>
                                        </g:if>
                                        <g:else>
                                            <web:badge badge="success">Active</web:badge>
                                        </g:else>
                                        <g:if test="${projectInstance.project.tutorials.size() == 0}">
                                            <web:badge badge="no-tutorial" class="text-danger-emphasis border border-danger-subtle">No Tutorial</web:badge>
                                        </g:if>
                                    </div>
                                </td>

                                <!-- Progress: two labelled mini bars -->
                                <td>
                                    <div class="project-manage-progress">
                                        <span class="text-body-secondary">Transcribed</span>
                                        <div class="progress" role="progressbar"
                                             aria-label="Transcribed" aria-valuenow="${fieldValue(bean: projectInstance, field: "percentTranscribed")}" aria-valuemin="0" aria-valuemax="100">
                                            <div class="progress-bar bg-primary" style="width:${fieldValue(bean: projectInstance, field: "percentTranscribed")}%"></div>
                                        </div>
                                        <span class="text-end text-nowrap tnum">${formatNumber(number: fieldValue(bean: projectInstance, field: "percentTranscribed"), type: 'number', maxFractionDigits: 1)}%</span>
                                        <span class="text-body-secondary">Validated</span>
                                        <div class="progress" role="progressbar"
                                             aria-label="Validated" aria-valuenow="${fieldValue(bean: projectInstance, field: "percentValidated")}" aria-valuemin="0" aria-valuemax="100">
                                            <div class="progress-bar bg-success" style="width:${fieldValue(bean: projectInstance, field: "percentValidated")}%"></div>
                                        </div>
                                        <span class="text-end text-nowrap tnum">${formatNumber(number: fieldValue(bean: projectInstance, field: "percentValidated"), type: 'number', maxFractionDigits: 1)}%</span>
                                    </div>
                                </td>

                                <!-- Storage: backend + size -->
                                <td class="text-end small">
                                    <div class="tnum text-nowrap">
                                        <span class="me-2" data-id="${projectInstance.project.id}">${projectInstance.project.getProjectSizeFormatted()}</span>
                                        <g:if test="${projectInstance.projectUsesS3}">
                                            <i class="bi bi-cloud me-1" title="S3" aria-hidden="true"></i>
                                        </g:if>
                                        <g:else>
                                            <i class="bi bi-hdd me-1" title="Local Storage" aria-hidden="true"></i>
                                        </g:else>
                                    </div>
                                </td>

                                <!-- Actions -->
                                <td class="text-end">
                                    <div class="btn-group btn-group-sm" role="group" aria-label="Expedition actions">
                                        <!-- Toggle Status -->
                                        <g:if test="${projectInstance.project.inactive}">
                                            <g:if test="${projectInstance.project.archived}">
                                                <span class="btn-group btn-group-sm" tabindex="0" role="button" aria-disabled="true" aria-label="You cannot activate an archived expedition" data-bs-toggle="tooltip" title="You cannot activate an archived expedition">
                                                    <button class="btn btn-light text-dark border" disabled aria-label="You cannot activate an archived expedition"><i class="bi bi-toggle-off" aria-hidden="true"></i></button>
                                                </span>
                                            </g:if>
                                            <g:else>
                                                <button class="btn btn-light text-dark border toggle-project-status" data-bs-toggle="tooltip" title="Activate Expedition" aria-label="Activate Expedition"><i class="bi bi-toggle-off" aria-hidden="true"></i></button>
                                            </g:else>
                                        </g:if>
                                        <g:else>
                                            <button class="btn btn-light text-primary border toggle-project-status" data-bs-toggle="tooltip" title="Deactivate Expedition" aria-label="Deactivate Expedition"><i class="bi bi-toggle-on" aria-hidden="true"></i></button>
                                        </g:else>

                                        <!-- Export -->
                                        <button class="btn btn-light text-dark border export-project" data-bs-toggle="tooltip" title="View data" aria-label="View data"><i class="bi bi-table" aria-hidden="true"></i></button>

                                        <!-- Clone -->
                                        <button class="btn btn-light text-dark border clone-project" data-bs-toggle="tooltip" title="Clone" aria-label="Clone"><i class="bi bi-copy" aria-hidden="true"></i></button>

                                        <!-- Download Archive -->
                                        <g:if test="${!projectInstance.project.archived}">
                                            <button class="btn btn-light text-dark border download-archive" data-project-id="${projectInstance.project.id}"
                                                data-href="${createLink(controller: "project", action: "downloadImageArchive", id: projectInstance.project.id, params: params)}"
                                                data-bs-toggle="tooltip" title="Download" aria-label="Download"><i class="bi bi-download" aria-hidden="true"></i></button>
                                        </g:if>
                                        <g:else>
                                            <span class="btn-group btn-group-sm" tabindex="0" role="button" aria-disabled="true" aria-label="You cannot download images from an archived expedition" data-bs-toggle="tooltip" title="You cannot download images from an archived expedition">
                                                <button class="btn btn-light text-dark border" disabled aria-label="You cannot download images from an archived expedition"><i class="bi bi-download" aria-hidden="true"></i></button>
                                            </span>
                                        </g:else>

                                        <!-- Archive -->
                                        <g:if test="${!projectInstance.project.archived}">
                                            <button class="btn btn-outline-danger archive-project" data-project-name="${projectInstance.project.name}"
                                                data-href="${createLink(controller: "project", action: "archive", id: projectInstance.project.id, params: params)}"
                                                data-bs-toggle="tooltip" data-bs-placement="left" title="Archive Expedition" aria-label="Archive Expedition"><i class="bi bi-archive" aria-hidden="true"></i></button>
                                        </g:if>
                                        <g:else>
                                            <span class="btn-group btn-group-sm" tabindex="0" role="button" aria-disabled="true" aria-label="This expedition has already been archived." data-bs-toggle="tooltip" data-bs-placement="left" title="This expedition has already been archived.">
                                                <button class="btn btn-outline-danger" disabled aria-label="This expedition has already been archived."><i class="bi bi-archive" aria-hidden="true"></i></button>
                                            </span>
                                        </g:else>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                    </tbody>
                </table>

                <cl:paginate total="${archiveProjectInstanceListSize ?: 0}" action="manage" params="${params}"/>

            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">
jQuery(function($) {
    const BASE_URL = "${createLink(controller: 'project', action: 'manage')}";
    const PAGE_PARAMS = ['q', 'institutionFilter', 'statusFilter', 'sort', 'order', 'max', 'offset'];

    $.extend({
        postGo: function(url, params) {
            let $form = $("<form>")
                .attr("method", "post")
                .attr("action", url);
            $.each(params, function(name, value) {
                $("<input type='hidden'>")
                    .attr("name", name)
                    .attr("value", value)
                    .appendTo($form);
            });
            $form.appendTo("body");
            $form.submit();
        }
    });

    $(".export-project").click(function(e) {
            e.preventDefault();
            let projectId = $(this).parents("[data-project-id]").attr("data-project-id");
            let options = {
                title:'Export all tasks',
                url:"${createLink(controller: "task", action: "exportOptionsFragment", params: [exportCriteria: 'all']).encodeAsJavaScript()}&projectId=" + projectId
            };
            bvp.showModal(options);
        });

    $(".clone-project").click(function(e) {
        e.preventDefault();
        let oldProjectId = $(this).parents("[data-project-id]").attr("data-project-id");

        if (oldProjectId) {
            bvp.showModal({
                url:"${createLink(action: 'cloneProjectFragment')}?sourceProjectId=" + oldProjectId,
                title:"Clone Expedition"
            });
        }
    });

    $('.archive-project').click(function(e) {
        e.preventDefault();
        let $this = $(this);
        let href = $this.data('href');
        let name = $this.data('projectName');
        bvp.confirm("Are you sure you wish to archive \"" + name + "\"?  Note that this will remove all task images and there may not be any backups!", function() {
            $.postGo(href);
        });
    });

    $('.download-archive').click(function(e) {
        e.preventDefault();
        let $this = $(this);

        window.location = $this.data('href');
    });

    $("#searchbox").keydown(function(e) {
        if (e.keyCode === 13) {
            bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
        }
    });

    $("#btnSearch").click(function(e) {
        e.preventDefault();
        bvp.doSearch('searchbox', BASE_URL, PAGE_PARAMS);
    });

    $('.statusFilter').change(function() {
        let filter = $(this).val();
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'statusFilter': filter});
    });

    $('.institutionFilter').change(function() {
        let filter = $(this).val();
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'institutionFilter': filter});
    });

    $(".toggle-project-status").click(function (e) {
        e.preventDefault();

        const projectId = $(this).closest('tr').attr("data-project-id");
        let url = "${createLink(controller: 'project', action: 'toggleProjectInactivity')}/" + projectId;
        url = bvp.getNewLink(url, window.location.search, PAGE_PARAMS, {});

        $('<form/>', { action: url, method: 'POST' }).append(
            $('<input>', {type: 'hidden', id: 'verifyId', name: 'verifyId', value: projectId})
        ).appendTo('body').submit();
    });

    function hydrateTooltips() {
        const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]');
        tooltipTriggerList.forEach(tooltipTriggerEl => new bootstrap.Tooltip(tooltipTriggerEl, {
            customClass: 'project-manage-tooltip',
            popperConfig: config => ({
                ...config,
                modifiers: [...config.modifiers, { name: 'computeStyles', options: { adaptive: false } }]
            })
        }));
    }
    hydrateTooltips();

});
</asset:script>
</body>
</html>
