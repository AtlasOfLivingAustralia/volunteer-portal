<%@ page import="au.org.ala.volunteer.User" %>
<%@ page import="au.org.ala.volunteer.DateConstants" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-admin">
    <meta name="admin-nav" content="tags">
    <g:set var="entityNamePlural" value="${message(code: 'default.label.category.plural.label', default: 'Tag Categories')}"/>
    <title><cl:pageTitle title="${message(code: 'default.admin.entity.title.label', args: [entityNamePlural], default: 'Manage Tags')}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.admin.entity.title.label', args: [entityNamePlural], default: 'Tags')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.admin.entity.title.label', args: [entityNamePlural], default: 'Tags')}</h1>
            <p class="text-body-secondary mb-0">Manage tag categories and their tags.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <a class="btn btn-primary" href="${createLink(action: 'createCategory')}">
                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>
                <g:message code="label.create.category.label" default="Create Tag Category"/>
            </a>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>This page lists tag categories, their tag counts, colours and creation details.</p>
                <dl class="row mb-0">
                    <dt class="col-sm-3">Edit</dt>
                    <dd class="col-sm-9">Select a category name to edit its details and manage its tags.</dd>
                    <dt class="col-sm-3">Delete</dt>
                    <dd class="col-sm-9 mb-0">Delete a non-default category and its associated tags.</dd>
                </dl>
            </div>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <web:badge badge="default" class="me-1">${formatNumber(number: labelCategories?.size() ?: 0, format: '###,###')} ${entityNamePlural} found</web:badge>
        </div>
        <div class="table-responsive">
            <table class="table table-hover align-middle border-top mb-3 dv-table">
                <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-body-secondary">
                        <th scope="col"><g:message code="label.category.name.label" default="Category"/></th>
                        <th scope="col" class="text-end"><g:message code="label.category.labelcount.label" default="No. Tags"/></th>
                        <th scope="col"><g:message code="label.category.labelcolour.label" default="Tag Colour"/></th>
                        <th scope="col"><g:message code="label.category.datecreated.label" default="Date Updated"/></th>
                        <th scope="col"><g:message code="label.category.createdby.label" default="Created By"/></th>
                        <th scope="col"><span class="visually-hidden">Actions</span></th>
                    </tr>
                </thead>
                <tbody class="fs-7">
                <g:each in="${labelCategories}" status="i" var="labelCategory">
                    <tr class="${(i % 2) == 0 ? 'even' : 'odd'}" categoryId="${labelCategory.id}">
                        <g:set var="labelColourClass" value="${(!labelCategory.labelColour ? 'base' : labelCategory.labelColour)}"/>
                        <td class="ps-3" style="width: 35%;"><g:link action="editCategory" class="fw-semibold text-decoration-none" id="${labelCategory.id}">${labelCategory.name}</g:link></td>
                        <td class="text-end" style="width: 8%;">${labelCategory.labels?.size()}</td>
                        <td><web:badge badge="${labelColourClass}">Example Tag</web:badge></td>
                        <td class="text-nowrap">${formatDate(date: labelCategory.updatedDate, format: DateConstants.DATE_TIME_FORMAT)}</td>
                        <td>${labelCategory.createdBy == 0L ? "System" : User.get(labelCategory.createdBy).displayName}</td>
                        <td class="text-end">
                            <g:if test="${!labelCategory.isDefault}">
                                <div class="btn-group btn-group-sm" role="group" aria-label="Tutorial Actions">
                                    <button type="button" class="btn btn-sm btn-danger delete-label-button"
                                            data-href="${createLink(controller: 'label', action: 'deleteCategory', id: labelCategory.id)}"
                                            title="Delete Category" aria-label="Delete Category">
                                        <i class="bi bi-x-lg" aria-hidden="true"></i>
                                    </button>
                                </div>
                            </g:if>
                        </td>
                    </tr>
                </g:each>
                </tbody>
            </table>
        </div>
    </div>
</div>
<asset:script type="text/javascript">
$(function($) {
    $.extend({
        postGo: function(url, params) {
            var $form = $("<form>")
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

    $('.delete-label-button').click(function(event) {
        event.stopPropagation();
        var $this = $(this);
        var href = $this.data('href');

        bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: ['category AND all its associated labels'])}', function() {
            $.postGo(href);
        });
    });

});
</asset:script>
</body>
</html>