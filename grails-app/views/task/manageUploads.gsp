<%@ page import="au.org.ala.volunteer.Institution" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-admin">
    <meta name="admin-nav" content="task-uploads">
    <title><cl:pageTitle title="${g.message(code:"task.manage.upload.label", default:"Manage Task Uploads")}" /></title>

    <style>
        .task-error-count {
            padding-left: 0.6rem;
            padding-right: 0.6rem;
        }

        .task-descriptor-institution {
            font-size: 0.8rem;
            font-style: italic;
            margin-left: 10px;
        }

        .action-button {
            margin-left: 3px;
        }
    </style>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'task.manage.upload.label', default: 'Manage Task Uploads')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'task.manage.upload.label', default: 'Manage Task Uploads')}</h1>
            <p class="text-body-secondary mb-0">Review queued task images and manage upload retries or errors.</p>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row mb-2 g-2">
                <div class="col-lg-6">
                    <g:select class="form-select institutionFilter"
                              name="institutionFilter"
                              from="${institutionList}"
                              optionKey="id"
                              value="${params?.institutionFilter}"
                              noSelection="['':'- Filter by Institution -']" />
                </div>
                <div class="col-lg-6">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Task Images" placeholder="Search task images..." />
                </div>
            </div>
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: taskListCount ?: 0, format: '###,###')} Tasks found</web:badge>
                </div>
            </div>
        </div>

        <div class="table-responsive">
                    <table class="table table-hover align-middle border-top mb-0 task-descriptor-table" style="table-layout: fixed; width: 100%;">
                        <thead class="table-light">
                            <tr class="fs-7 text-uppercase text-muted border-bottom">
                                <th scope="col" style="width: 33%;"><cl:sortTableByColumn property="externalIdentifier"
                                                  title="${message(code: 'task.externalIdentifier.label')}"
                                                  params="${params}"/></th>

                                <th scope="col" style="width: 33%;"><cl:sortTableByColumn property="project"
                                                  title="${message(code: 'project.name.label')}"
                                                  params="${params}"/></th>

                                <th scope="col"><cl:sortTableByColumn property="retriesRemaining"
                                                  title="${message(code: 'task.manage.retriesRemaining.label')}"
                                                  params="${params}"/></th>

                                <th scope="col"><cl:sortTableByColumn property="dateUpdated"
                                                  title="${message(code: 'task.manage.dateUpdated.label')}"
                                                  params="${params}"/></th>

                                <th><span class="visually-hidden">Actions</span></th>
                            </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${taskList}" status="i" var="taskUpload">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}" taskId="${taskUpload.id}">
                                <td style="width: 33%;">
                                    <span class="d-block text-truncate fw-semibold" title="${taskUpload.externalIdentifier}">${taskUpload.externalIdentifier}</span>
                                    <span class="d-block fs-8 text-body-secondary fw-mono" title="Task ID">${taskUpload.id}</span>
                                </td>
                                <td style="width: 33%; max-width: 33%;">
                                    <div class="d-flex align-items-center gap-2">
                                        <g:link controller="project" action="show" id="${taskUpload.projectId}"
                                                class="flex-grow-1 text-truncate fw-semibold text-decoration-none"
                                                style="min-width: 0;"
                                                title="${taskUpload.project}">
                                            ${taskUpload.project}
                                        </g:link>
                                        <g:if test="${taskUpload.projectIsArchived}">
                                            <web:badge badge="archived">Archived</web:badge>
                                        </g:if>
                                        <g:if test="${taskUpload.projectIsInactive}">
                                            <web:badge badge="inactive">Inactive</web:badge>
                                        </g:if>
                                        <g:else>
                                            <web:badge badge="success">Active</web:badge>
                                        </g:else>
                                    </div>
                                    <g:if test="${!params.institutionFilter}">
                                        <span class="task-descriptor-institution">(${taskUpload.institution})</span>
                                    </g:if>
                                </td>
                                <td class="row-centered">${taskUpload.retriesRemaining}</td>
                                <td class="text-nowrap"><g:formatDate date="${taskUpload.dateUpdated}" format="dd/MM/yyyy HH:mm:ss"/></td>
                                <td class="text-nowrap">
                                    <button role="button" class="btn btn-sm btn-warning action-button task-error-count fw-semibold"
                                            data-task-id="${taskUpload.id}"
                                            data-href="${createLink(controller: "task", action: "taskDescriptorErrors", id: taskUpload.id)}"
                                            data-external-id="${taskUpload.externalIdentifier}"
                                            title="${message(code: "task.manage.view.errors.label", default: "View Upload Errors")}">
                                        ${taskUpload.errorCount}
                                    </button>

                                    <button role="button" class="btn btn-sm btn-light border action-button reset-task-descriptor"
                                        data-href="${createLink(controller: "task", action: "resetTaskDescriptorRetries", id: taskUpload.id, params: params)}"
                                        title="${message(code: "task.manage.resetRetries.label", default: "Reset Retries")}" aria-label="${message(code: 'task.manage.resetRetries.label', default: 'Reset Retries')}"><i class="bi bi-arrow-clockwise" aria-hidden="true"></i></button>

                                    <button role="button" class="btn btn-sm btn-danger action-button delete-task-descriptor"
                                            data-image-name="${taskUpload.externalIdentifier}"
                                            data-href="${createLink(controller: "task", action: "deleteTaskDescriptor", id: taskUpload.id, params: params)}"
                                            title="${message(code: "task.manage.delete.label", default: "Delete Queued Task")}" aria-label="${message(code: 'task.manage.delete.label', default: 'Delete Queued Task')}"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>

                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 px-3 py-3">
                        <button role="button" class="btn btn-danger" id="btnDeleteAllTasks"
                            data-href="${createLink(controller: 'task', action: 'deleteTaskDescriptorList', params: params)}">Delete All Listed Tasks</button>
                        <cl:paginate total="${taskListCount ?: 0}" action="manageProjectTaskUploads" params="${params}"/>
                    </div>
        </div>
    </div>
</div>

<div id="taskErrorsModal" class="modal fade" tabindex="-1" role="dialog" style="max-height: 90vh;" aria-hidden="true">
    <div class="modal-dialog modal-lg" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Task Descriptor Errors</h5>
                <button type="button" class="btn-close align-self-start" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="text-center"><em>Loading…</em></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">
jQuery(function($) {
    $.extend({
        postGo: function(url, params) {
            var $form = $("<form>").attr("method", "post").attr("action", url);
            $.each(params, function(name, value) {
                if ($.isArray(value) || Array.isArray(value)) {
                    $("<input type='hidden'>").attr("name", name + "[]").attr("value", value).appendTo($form);
                } else {
                    $("<input type='hidden'>").attr("name", name).attr("value", value).appendTo($form);
                }
            });
            $form.appendTo("body");
            $form.submit();
        }
    });

    $("#searchbox").keydown(function(e) {
        if (e.keyCode === 13) {
            doProjectSearch();
        }
    });

    $("#btnSearch").click(function(e) {
        e.preventDefault();
        doProjectSearch();
    });

    $('.institutionFilter').change(function() {
        let filter = $(this).val();

        window.location = "${createLink(controller: 'task', action: 'manageProjectTaskUploads')}" +
            "?q=" + encodeURIComponent("${params.q?.encodeAsJavaScript()}") +
            "&institutionFilter=" + encodeURIComponent(filter);
    });

    function doProjectSearch() {
        var q = $("#searchbox").val();

        window.location = "${createLink(controller: 'task', action: 'manageProjectTaskUploads')}" +
            "?institutionFilter=${params.institutionFilter}&q=" +
            encodeURIComponent(q);
    }

    function bindConfirm(selector, safe, messageFn) {
        if (safe === undefined) {
            safe = false;
        }
        $(selector).click(function(e) {
            var href = $(this).data('href');
            var name = $(this).data('imageName');
            if (safe) {
                bvp.confirmSafe(messageFn(name), function() {
                    $.postGo(href);
                });
            } else {
                bvp.confirm(messageFn(name), function() {
                    $.postGo(href);
                });
            }
        });
    }

    bindConfirm('.delete-task-descriptor', false, function(name) {
      return 'Are you sure you wish to delete the task descriptor (image upload) for "' + name + '"?';
    });

    bindConfirm('.reset-task-descriptor', true, function() {
      return 'Are you sure you wish to reset the retries remaining for this task descriptor (image upload)?';
    });

    $('#btnDeleteAllTasks').click(function(e) {
        var $this = $(this);
        var href = $this.data('href');
        bvp.confirm("Are you sure you wish to delete ALL the listed task descriptors (image uploads)?", function() {
            let idListParams = {taskDescriptorIds: getTaskDescriptorIds()};
            $.postGo(href, idListParams);
        });
    });

    function getTaskDescriptorIds() {
        var ids = [];
        $('tr[taskId]').each(function() {
            ids.push($(this).attr('taskId'));
        });
        return ids;
    }

    // bind modal open for task errors
    $('.task-error-count').click(function(e) {
        e.preventDefault();
        var $btn = $(this);
        var href = $btn.data('href');
        var externalId = $btn.data('externalId');

        var $modal = $('#taskErrorsModal');
        $modal.find('.modal-title').text('Errors for Task ' + externalId);
        $modal.find('.modal-body').html('<div class="text-center"><em>Loading…</em></div>');
        // $modal.modal('show');
        bootstrap.Modal.getOrCreateInstance(document.getElementById('taskErrorsModal')).show();

        $.get(href, function(html) {
            // expect server to return an HTML fragment
            $modal.find('.modal-body').html(html);
            trimStackTrace();
        }).fail(function() {
            $modal.find('.modal-body').html('<div class="text-danger">Unable to load errors. Please try again.</div>');
        });
    });

    function trimStackTrace() {
        new Cuttr('.stackTrace', {
            //options here
            truncate: 'words',
            length: 10,
            readMore: true,
            readMoreText: 'Show',
            readLessText: 'Hide',
            readMoreBtnPosition: 'after',
            readMoreBtnAdditionalClasses: 'btn btn-sm btn-outline-secondary'
        });
    }

});
</asset:script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/cuttr/1.4.3/cuttr.min.js"></script>
</body>
</html>