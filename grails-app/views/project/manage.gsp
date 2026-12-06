<%@ page import="au.org.ala.volunteer.DateConstants; au.org.ala.volunteer.AchievementDescription" %>
<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'project.name.label', default: 'Expedition')}"/>
    <title><cl:pageTitle title="${g.message(code:"project.manage.label", default:"Manage Expeditions")}" /></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.13.2/font/bootstrap-icons.min.css">
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'project.manage.label', default: 'Manage Expeditions')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
            [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]
    %>

    <cl:ifAdmin>
        <a class="btn btn-primary" href="${createLink(action: "create")}">
            <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Create Expedition
        </a>
    </cl:ifAdmin>
</cl:headerContent>
<div class="container" role="main">
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-4 fw-bold text-dark">Management Information</h4>
            <div class="accordion" id="expedition-accordion">
                <div class="accordion-item">
                    <h2 class="accordion-header mt-0" id="headingOne">
                        <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse"
                                data-bs-target="#expedition-information" aria-expanded="false"
                                aria-controls="expedition-information">
                            Expedition Management Information
                        </button>
                    </h2>
                    <div id="expedition-information" class="accordion-collapse collapse"
                         aria-labelledby="headingOne" data-bs-parent="#expedition-accordion">
                        <div class="accordion-body">
                            <p>
                                This page is your expedition management console. It lists all expeditions within your institution, displaying
                                information such as active and archive status and disk usage.
                            </p>
                            <p>
                                This tool provides useful information about the expedition and allows you to perform a number of
                                functions on your expedition.
                            </p>
                            <p>
                                You can filter expeditions by status or by expedition name.
                            </p>
                            <ul>
                                <li><b>Status filter:</b> To filter the expedition list by either inactive, archived or vice versa,
                                    select a status from the filter select list.</li>
                                <li><b>Expedition Name search:</b> To filter the list with a search term, enter a key word and
                                    press enter or click the search icon.</li>
                                <li><b>Completion %:</b> This displays the percentage of transcriptions and validations respectively
                                    of the expedition.</li>
                                <li><b>Size:</b> This is the amount of physical disk the expedition is using.</li>
                            </ul>
                            <p><b>Actions:</b></p>
                            <ul>
                                <li><b>Edit:</b> Click on the expedition name to access the expedition settings.</li>
                                <li><b>Activate/Deactivate:</b> Click on the toggle action button to toggle the expedition's
                                    activity status. Inactive expeditions are hidden from transcribers.</li>
                                <li><b>Clone:</b> The Clone action allows you to clone the expedition and it's current settings
                                    to a new, empty expedition. This is useful if you need to create multiple expeditions of the same type.</li>
                                <li><b>Download Task Images:</b> This creates a zip archive of all the expedition's task images for download.</li>
                                <li><b>Archive Expedition:</b> This deletes ALL task images from the expedition and updates the
                                    expedition to inactive and archived. This is to ensure the DigiVol system does not fill up it's
                                    disk resources. It's encouraged to archive expeditions once they have been completed and exported. <br/>
                                    <b>Note:</b> This action is final and not reversable. Please ensure you have backed up your
                                    task images first!</li>
                            </ul>
                        </div>
                    </div>
                </div>
                <cl:ifSiteAdmin>
                    <div class="accordion-item">
                        <h2 class="accordion-header mt-0" id="headingTwo">
                            <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse"
                                    data-bs-target="#expedition-disk-usage" aria-expanded="false"
                                    aria-controls="expedition-disk-usage">
                                Disk Usage Statistics
                            </button>
                        </h2>
                        <div id="expedition-disk-usage" class="accordion-collapse collapse"
                             aria-labelledby="headingTwo" data-bs-parent="#expedition-accordion">
                            <div class="accordion-body">
                                <p>
                                    The following disk usage statistics are for the local disk only. If your institution is using AWS S3 for image storage, those images are not included in these statistics.
                                </p>
                                <g:if test="${imageStoreStats.total > 0}">
                                    <g:set var="diskUsagePercent" value="${(imageStoreStats.total - imageStoreStats.free) * 100.0 / imageStoreStats.total}"/>
                                    <div id="disk-usage-label" class="mb-1">
                                        <g:message code="system.space.percentFull" default="Percent full"/>:
                                        <g:formatNumber number="${diskUsagePercent}" type="number" maxFractionDigits="3"/>%
                                    </div>
                                    <div class="progress mb-2" role="progressbar" aria-labelledby="disk-usage-label"
                                         aria-valuenow="${diskUsagePercent.toPlainString()}" aria-valuemin="0" aria-valuemax="100">
                                        <div class="progress-bar bg-primary" style="width: ${diskUsagePercent.toPlainString()}%;"></div>
                                    </div>
                                    <ul class="list-unstyled d-flex flex-wrap gap-3 mb-0 small">
                                        <li><g:message code="system.space.usable" default="Usable space"/>: <cl:formatFileSize size="${imageStoreStats.usable}"/></li>
                                        <li><g:message code="system.space.free" default="Free space"/>: <cl:formatFileSize size="${imageStoreStats.free}"/></li>
                                        <li><g:message code="system.space.total" default="Total space"/>: <cl:formatFileSize size="${imageStoreStats.total}"/></li>
                                    </ul>
                                </g:if>
                                <g:else>
                                    <p class="mb-0"><g:message code="system.space.unavailable" default="Local disk usage is unavailable."/></p>
                                </g:else>
                            </div>
                        </div>
                    </div>
                </cl:ifSiteAdmin>
            </div>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-body">
            <div class="row g-2">
                <div class="col-md-6">

                        <g:select class="form-select institutitonFilter" name="institutionFilter" from="${institutionList}"
                                  optionKey="id"
                                  value="${params?.institutionFilter}" noSelection="['':'- Filter by Institution -']" />

                </div>
                <div class="col-md-6">

                        <g:select class="form-select statusFilter" name="statusFilter" from="${statusFilterList}"
                                    optionKey="key" optionValue="value"
                                  value="${params?.statusFilter}" noSelection="['':'- Filter by Status -']" />

                </div>
            </div>
            <div class="row g-2" style="margin-top: 8px;">
                <div class="col-md-10">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Expeditions" placeholder="Search expeditions..." />
                </div>
                <div class="col-md-2 text-end">
                    <a href="${createLink(action: 'manage')}" class="btn btn-sm btn-outline-secondary">Reset</a>
                </div>
            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: archiveProjectInstanceListSize ?: 0, format: '###,###')} Expeditions found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-12 table-responsive">

                    <table class="table table-hover align-middle border-top mb-3">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-body-secondary">
                            <th scope="col" style="max-width:550px;">
                                <cl:sortTableByColumn property="name" title="${message(code: 'project.name.label')}" params="${params}" />
                                <span class="ms-1 fs-8">
                                    (<cl:sortTableByColumn property="dateCreated" title="${message(code: 'project.dateCreated.label')}" params="${params}" />,
                                    <cl:sortTableByColumn property="numTasks" title="${message(code: 'project.numTasks.label')}" params="${params}" />)</span>
                            </th>
                            <th scope="col" style="max-width:200px;"><cl:sortTableByColumn property="status" title="${message(code: 'project.status.label')}" params="${params}" /></th>
                            <th scope="col" style="min-width:180px;">Progress</th>
                            <th scope="col" class="text-end"><cl:sortTableByColumn property="sizeInBytes" title="${message(code: 'project.manage.size.label')}" params="${params}" /></th>
                            <th scope="col" class="text-end"><span class="visually-hidden">Actions</span></th>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                            <g:each in="${archiveProjectInstanceList}" status="i" var="projectInstance">
                                <tr data-project-id="${projectInstance.project.id}">
                                    <!-- Name + metadata stacked -->
                                    <td>
                                        <g:link action="edit" class="fw-semibold text-decoration-none" id="${projectInstance.project.id}" title="${projectInstance.project.name}">${fieldValue(bean: projectInstance.project, field: "name")}</g:link>
%{--                                        <a href="#" class="fw-semibold text-decoration-none">ECOCEAN Whale Shark Expedition 2</a>--}%
                                        <div class="small text-muted">
                                            <span class="fw-mono">${projectInstance.project.id}</span> · Created
                                                <g:formatDate date="${projectInstance.project.dateCreated}" format="${DateConstants.DATE_FORMAT_SHORT_REV}"/> · ${projectInstance.numTasks} tasks
                                        </div>
                                    </td>

                                    <!-- Status: labelled badges instead of bare icons -->
                                    <td>
                                        <div class="d-flex flex-wrap gap-1">
                                        <g:if test="${projectInstance.project.archived}">
                                            <web:badge badge="archived">
                                                <i class="bi bi-file-earmark-zip me-1" aria-hidden="true"></i>Archived
                                            </web:badge>
                                        </g:if>
                                        <g:if test="${projectInstance.project.inactive}">
                                            <web:badge badge="inactive" class="border border-warning-subtle">
                                                <i class="bi bi-eye-slash me-1" aria-hidden="true"></i>Inactive
                                            </web:badge>
                                        </g:if>
                                            <g:if test="${projectInstance.project.tutorials.size() == 0}">
                                                <web:badge badge="no-tutorial" class="border border-danger">
                                                    <i class="bi bi-exclamation-triangle me-1" aria-hidden="true"></i>No Tutorial
                                                </web:badge>
                                            </g:if>
                                        </div>
                                    </td>

                                    <!-- Progress: two labelled mini bars -->
                                    <td>
                                        <div class="d-flex justify-content-between small">
                                            <span class="text-body-secondary">Transcribed</span><span class="fw-semibold">${fieldValue(bean: projectInstance, field: "percentTranscribed")}%</span>
                                        </div>
                                        <div class="progress mb-2" style="height:6px" role="progressbar"
                                             aria-label="Transcribed" aria-valuenow="${fieldValue(bean: projectInstance, field: "percentTranscribed")}" aria-valuemin="0" aria-valuemax="100">
                                            <div class="progress-bar bg-primary" style="width:${fieldValue(bean: projectInstance, field: "percentTranscribed")}%"></div>
                                        </div>

                                        <div class="d-flex justify-content-between small">
                                            <span class="text-body-secondary">Validated</span><span class="fw-semibold">${fieldValue(bean: projectInstance, field: "percentValidated")}%</span>
                                        </div>
                                        <div class="progress" style="height:6px" role="progressbar"
                                             aria-label="Validated" aria-valuenow="${fieldValue(bean: projectInstance, field: "percentValidated")}" aria-valuemin="0" aria-valuemax="100">
                                            <div class="progress-bar bg-success" style="width:${fieldValue(bean: projectInstance, field: "percentValidated")}%"></div>
                                        </div>
                                    </td>

                                    <!-- Storage: backend + size -->
                                    <td class="text-end">
                                    <g:if test="${projectInstance.projectUsesS3}">
                                        <web:badge badge="info-subtle" class="border border-primary">
                                            <i class="bi bi-cloud me-1" aria-hidden="true"></i>S3
                                        </web:badge>
                                    </g:if>
                                    <g:else>
                                        <web:badge class="bg-body-secondary text-body border">
                                            <i class="bi bi-hdd me-1" aria-hidden="true"></i>Local
                                        </web:badge>
                                    </g:else>
                                        <div class="small text-body-secondary mt-1"><span data-id="${projectInstance.project.id}">${projectInstance.project.getProjectSizeFormatted()}</span></div>
                                    </td>

                                    <!-- Actions -->
                                    <td class="text-end">
                                        <div class="btn-group btn-group-sm" role="group" aria-label="Expedition actions">
                                            <!-- Toggle Status -->
                                <g:if test="${projectInstance.project.inactive}">
                                    <g:if test="${projectInstance.project.archived}">
                                            <button class="btn btn-light border" data-bs-toggle="tooltip" title="You cannot activate an archived expedition" disabled aria-label="You cannot activate an archived expedition"><i class="bi bi-toggle-off" aria-hidden="true"></i></button>
                                    </g:if>
                                    <g:else>
                                            <button class="btn btn-light border toggle-project-status" data-bs-toggle="tooltip" title="Activate Expedition" aria-label="Activate Expedition"><i class="bi bi-toggle-off" aria-hidden="true"></i></button>
                                    </g:else>
                                </g:if>
                                <g:else>
                                            <button class="btn btn-light border toggle-project-status" data-bs-toggle="tooltip" title="Deactivate Expedition" aria-label="Deactivate Expedition"><i class="bi bi-toggle-on" aria-hidden="true"></i></button>
                                </g:else>
                                            <!-- Export -->
                                            <button class="btn btn-light border export-project" data-bs-toggle="tooltip" title="View data" aria-label="View data"><i class="bi bi-table" aria-hidden="true"></i></button>

                                            <!-- Clone -->
                                            <button class="btn btn-light border clone-project" data-bs-toggle="tooltip" title="Clone" aria-label="Clone"><i class="bi bi-copy" aria-hidden="true"></i></button>

                                            <!-- Download Archive -->
                                <g:if test="${!projectInstance.project.archived}">
                                            <button class="btn btn-light border download-archive" data-project-id="${projectInstance.project.id}"
                                                    data-href="${createLink(controller: "project", action: "downloadImageArchive", id: projectInstance.project.id, params: params)}"
                                                    data-bs-toggle="tooltip" title="Download" aria-label="Download"><i class="bi bi-download" aria-hidden="true"></i></button>
                                </g:if>
                                <g:else>
                                            <button class="btn btn-light border" data-bs-toggle="tooltip" title="You cannot download images from an archived expedition" disabled aria-label="You cannot download images from an archived expedition"><i class="bi bi-download" aria-hidden="true"></i></button>
                                </g:else>

                                            <!-- Archive -->
                                <g:if test="${!projectInstance.project.archived}">
                                            <button class="btn btn-danger archive-project" data-project-name="${projectInstance.project.name}"
                                                    data-href="${createLink(controller: "project", action: "archive", id: projectInstance.project.id, params: params)}"
                                                    data-bs-toggle="tooltip" title="Archive Expedition" aria-label="Archive Expedition"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                                </g:if>
                                <g:else>
                                            <button class="btn btn-danger" data-bs-toggle="tooltip" title="This expedition has already been archived." disabled aria-label="This expedition has already been archived."><i class="bi bi-x-lg" aria-hidden="true"></i></button>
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
            bvp.doSearch('searchbox', url, PAGE_PARAMS);
        }
    });

    $("#btnSearch").click(function(e) {
        e.preventDefault();
        bvp.doSearch('searchbox', url, PAGE_PARAMS);
    });

    $('.statusFilter').change(function() {
        let filter = $(this).val();
        window.location = bvp.getNewLink(BASE_URL, window.location.search, PAGE_PARAMS, {'statusFilter': filter});
    });

    $('.institutitonFilter').change(function() {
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
        const tooltipList = [...tooltipTriggerList].map(tooltipTriggerEl => new bootstrap.Tooltip(tooltipTriggerEl));
    }
    hydrateTooltips();

});
</asset:script>
</body>
</html>
