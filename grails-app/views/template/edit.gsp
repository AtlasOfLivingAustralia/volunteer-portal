<%@ page import="au.org.ala.volunteer.Template" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="templates">
    <g:set var="entityName" value="${message(code: 'template.label', default: 'Template')}"/>
    <title><cl:pageTitle title="${message(code: 'default.edit.label', args: [entityName])}"/></title>
    <style>
        .collapse-toggle {
            border-radius: 5px;
        }
    </style>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.edit.label', args: [entityName])} - ${templateInstance.name}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: 'Manage Templates')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.edit.label', args: [entityName])} - ${templateInstance.name}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <button type="button" class="btn btn-outline-secondary" id="btnPreview">
                <i class="bi bi-tv me-2" aria-hidden="true"></i>Preview Template
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<cl:globalErrors bean="${templateInstance}"/>

<div id="edit-template">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Edit the template details, configured fields and view settings below.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form method="post">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} details</h2>
            <div class="card-body">
                <g:hiddenField name="id" value="${templateInstance?.id}"/>
                <g:hiddenField name="version" value="${templateInstance?.version}"/>

                <div class="mb-3">
                    <label for="name" class="form-label fw-semibold"><g:message code="template.name.label" default="Name"/><web:requiredStar/></label>
                    <g:textField name="name" class="form-control ${hasErrors(bean: templateInstance, field: 'name', 'is-invalid')}" maxlength="200" required="required" value="${templateInstance?.name}"/>
                    <cl:fieldError bean="${templateInstance}" field="name"/>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold"><g:message code="template.fields.label" default="Fields"/></label>
                    <div class="accordian" id="fieldAccordion">
                        <div class="accordion-item">
                            <h2 class="accordion-header d-flex align-items-center justify-content-between pe-2" id="fieldHeading">
                                <button class="accordion-button collapsed py-2 flex-grow-1" type="button" data-bs-toggle="collapse" data-bs-target="#collapseFieldList" aria-expanded="false" aria-controls="collapseFieldList">
                                    Configured Fields (${fields.size()})
                                </button>
                                <cl:templateEditableButton template="${templateInstance}" styleClass="btn btn-sm btn-outline-secondary ms-2 text-nowrap" id="btnEditFields" label="Edit Fields"/>
                            </h2>
                            <div id="collapseFieldList" class="accordion-collapse collapse" aria-labelledby="fieldHeading">
                                <div class="accordion-body">
                                    <div class="overflow-auto" style="max-height: 350px;">
                                        <ul class="list-group list-group-flush">
                                            <g:each in="${fields}" var="field">
                                                <li class="list-group-item d-flex justify-content-between align-items-center gap-3">
                                                    <div class="min-w-0">
                                                        <div class="fw-medium text-truncate">${field.label ?: field.fieldType?.label ?: field.fieldType?.name()}</div>
                                                        <div class="small text-body-secondary font-monospace">${field.fieldTypeClassifier ?: ''}</div>
                                                    </div>
                                                    <div class="d-flex align-items-center gap-2 flex-shrink-0">
                                                        <span class="badge text-bg-light border font-monospace">dwc:${field.fieldType}</span>
                                                        <span class="badge text-bg-secondary">${field.type}</span>
                                                    </div>
                                                </li>
                                            </g:each>
                                            <g:if test="${fields.size() == 0}">
                                                <li class="list-group-item d-flex justify-content-between align-items-center gap-3">
                                                    <div class="min-w-0">
                                                        <div class="fw-medium text-truncate">No fields configured</div>
                                                    </div>
                                                </li>
                                            </g:if>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="viewName" class="form-label fw-semibold"><g:message code="template.viewName.label" default="View Name"/></label>
                    <g:if test="${availableViews}">
                        <g:select from="${availableViews}" name="viewName" class="form-select ${hasErrors(bean: templateInstance, field: 'viewName', 'is-invalid')}" value="${templateInstance?.viewName}"/>
                    </g:if>
                    <g:else>
                        <g:textField name="viewName" class="form-control ${hasErrors(bean: templateInstance, field: 'viewName', 'is-invalid')}" value="${templateInstance?.viewName}"/>
                    </g:else>
                    <cl:fieldError bean="${templateInstance}" field="viewName"/>
                </div>

                <div class="mb-3" id="row-view-params-form" style="display: none;">
                </div>

                <div id="row-view-params-json" class="mb-3">
                    <label class="form-label fw-semibold" for="viewParamsJSON">
                        <g:message code="template.viewparams.label" default="Template View Parameters:"/>
                    </label>
                    <g:textArea name="viewParamsJSON" rows="8" class="form-control ${hasErrors(bean: templateInstance, field: 'viewParams', 'is-invalid')}"
                                value="${templateInstance.viewParams as grails.converters.JSON}" />
                    <cl:fieldError bean="${templateInstance}" field="viewParams"/>
                </div>

                <div class="mb-3 form-check">
                    <g:checkBox name="supportMultipleTranscriptions" class="form-check-input
                        ${hasErrors(bean: templateInstance, field: 'supportMultipleTranscriptions', 'is-invalid')}" checked="${templateInstance.supportMultipleTranscriptions}"/>
                    <label class="form-check-label fw-semibold" for="supportMultipleTranscriptions">
                        <g:message code="template.multipletanscriptions.label"
                                   default="Support multiple transcriptions per task?"/>
                    </label>
                    <cl:helpText>
                        <g:message code="template.multipletanscriptions.helptext" default="Ignored for Specimen and Fieldnote Expedition types."/>
                    </cl:helpText>
                    <cl:fieldError bean="${templateInstance}" field="supportMultipleTranscriptions"/>
                </div>

                <cl:ifSiteAdmin>
                    <div class="mb-3 form-check">
                        <g:checkBox name="isGlobal" class="form-check-input ${hasErrors(bean: templateInstance, field: 'isGlobal', 'is-invalid')}" checked="${templateInstance.isGlobal}"/>
                        <label class="form-check-label fw-semibold" for="isGlobal">
                            <g:message code="template.isglobal.label"
                                       default="Is a Global Template?"/>
                        </label>
                        <cl:helpText>
                            <g:message code="template.globaltemplate.helptext" default="A global template is available to all institutions."/>
                        </cl:helpText>
                        <cl:fieldError bean="${templateInstance}" field="isGlobal"/>
                    </div>

                    <div class="mb-3 form-check">
                        <g:checkBox name="isHidden" class="form-check-input ${hasErrors(bean: templateInstance, field: 'isHidden', 'is-invalid')}" checked="${templateInstance.isHidden}"/>
                        <label class="form-check-label fw-semibold" for="isHidden">
                            <g:message code="template.ishidden.label"
                                       default="Hide Template?"/>
                        </label>
                        <cl:helpText>
                            <g:message code="template.hidden.helptext" default="Hide this template from all users."/>
                        </cl:helpText>
                        <cl:fieldError bean="${templateInstance}" field="isHidden"/>
                    </div>
                </cl:ifSiteAdmin>
            </div>
        </section>
        <div class="d-flex align-items-center gap-3 mt-4">
            <g:actionSubmit class="btn btn-primary px-4" action="update"
                            value="${message(code: 'default.button.update.label', default: 'Update')}"/>
            <cl:ifSiteAdmin>
                <g:actionSubmit class="btn btn-danger delete" action="delete" id="deleteButton"
                                disabled="${templateInstance.projects?.size() > 0}"
                                title="${(templateInstance.projects?.size() > 0 ? "Delete is not allowed when template is linked to an existing expedition." : "Delete")}"
                                value="${message(code: 'default.button.delete.label', default: 'Delete')}"/>
            </cl:ifSiteAdmin>
        </div>
    </g:form>

    <section class="card shadow-sm mt-4">
        <div class="card-header bg-body-tertiary d-flex align-items-center justify-content-between gap-2">
            <h2 class="fs-6 fw-semibold mb-0"><g:message code="template.project.label" default="Projects that use this template:"/></h2>
            <button type="button" class="btn btn-sm btn-outline-secondary collapse-toggle" id="collapse-all-button" aria-label="Expand/Collapse all"><i id="collapse-all" class="bi bi-arrows-expand" title="Expand/Collapse all" aria-hidden="true"></i></button>
        </div>
        <div class="card-body">
            %{-- Accordian display --}%
            <div class="accordian" id="projectAccordian">
                <g:set var="instCounter" value="${0}"/>
                <g:each in="${projectUsageList}" var="institution">
                    <div class="accordion-item">
                        <h2 class="accordion-header" id="heading${instCounter}">
                            <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#collapse${instCounter}" aria-expanded="false" aria-controls="collapse${instCounter}">
                                ${(institution.key ? institution.key : "No institution")} ${(institution.value.size() > 0) ? "(${institution.value.size()})" : "" }
                            </button>
                        </h2>
                        <div id="collapse${instCounter}" class="accordion-collapse collapse" aria-labelledby="heading${instCounter}">
                            <div class="accordion-body">
                                <div class="overflow-auto" style="max-height: 350px;">
                                    <ul class="list-group list-group-flush">
                                    <g:each in="${institution.value}" var="project">
                                        <li class="list-group-item" style="font-size: 0.9em;"><g:link controller="project" action="show" id="${project.id}">${project.name}</g:link></li>
                                    </g:each>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                    <%
                        instCounter++
                    %>
                </g:each>
            </div>
        </div>
    </section>
</div>

<asset:javascript src="underscore" asset-defer=""/>
<asset:script type="text/javascript">

    $(document).ready(function() {
        $('#collapse-all-button').on('click', function () {
            const $collapses = $('#projectAccordian .collapse');
            const collapseAll = $collapses.filter('.show').length === $collapses.length;

            $collapses.each(function () {
                const collapse = bootstrap.Collapse.getOrCreateInstance(this, { toggle: false });
                collapseAll ? collapse.hide() : collapse.show();
            });

            $('#collapse-all')
                .toggleClass('bi-arrows-expand', collapseAll)
                .toggleClass('bi-arrows-collapse', !collapseAll);
        });

        $("#btnPreview").click(function(e) {
            e.preventDefault();
            window.open("${createLink(controller: 'template', action: 'preview', id: templateInstance.id)}", "TemplatePreview");
        });

        $("#btnEditFields").click(function(e) {
            e.preventDefault();
            window.location = "${createLink(controller: 'template', action: 'manageFields', id: templateInstance.id)}";
        });

        $('#row-view-params-form').on('change', 'input,textarea,select', function(e) {
            var formInputs = $('#row-view-params-form').find('input,textarea,select').filter(function(i,e) { return !e.name.startsWith("_");});
            var formObj = _.reduce(formInputs, function(memo, e) {
                var $e = $(e);
                var v;
                if ($e.attr('type') === 'checkbox') {
                  v = e.checked;
                } else {
                  v = $e.val();
                }
                memo[$e.prop('name')] = v;
                return memo;
            }, {});
            var $viewParamsJSON = $('#viewParamsJSON');
            var str = $viewParamsJSON.val();
            var params = jsonToParams(str);
            _.extend(params, formObj);
            var jsonString = paramsToJson(params);
            $viewParamsJSON.val(jsonString);
        });

        function addDefaults() {
            var $viewParamsJSON = $('#viewParamsJSON');
            var str = $viewParamsJSON.val();
            var params = jsonToParams(str);
            $('#row-view-params-form').find('[data-default]').each(function() {
                var $this = $(this);
                var name = $this.attr('name');
                var p = params[name];
                if (p === undefined) {
                    params[name] = $this.data('default');
                }
            });
            var jsonString = paramsToJson(params);
            $viewParamsJSON.val(jsonString);
        }

        function jsonToParams(json) {
          return JSON.parse(json, function(k,v) {
              if (k === '') { return v; }
              if (v === 'true') { return true; }
              if (v === 'false') { return false; }
              return v;
            });
        }

        function paramsToJson(params) {
            return JSON.stringify(params, function(k,v) {
              if (typeof v === 'boolean') { return v.toString(); }
              return v;
            }, 2);

        }

        function syncParamsFields() {
            var str = $('#viewParamsJSON').val();
            var params = jsonToParams(str);
            var $paramsForm = $('#row-view-params-form');
            _.each(_.keys(params), function(k) {
                $paramsForm.find('[name="'+k+'"]').each(function(i,e) {
                  var $e = $(e);
                  if ($e.attr('type') === 'checkbox') {
                    $(e).prop('checked', params[k]);
                  } else {
                    $e.val(params[k]);
                  }
                });
            });
        }

        $('#viewName').change(function(e) {
            var $this = $(this);
            var p = $.ajax('${createLink(controller: 'template', action: 'viewParamsForm', id: templateInstance.id)}?view=' + encodeURIComponent($this.val()));
            p.done(function(data, textStatus, jqXHR) {
                $('#row-view-params-form').css('display', 'initial').html(data);
                addDefaults();
                updateHelpTips();
                syncParamsFields();
            });

            p.fail(function(jqXHR, textStatus, errorThrown) {
              $('#row-view-params-form').css('display', 'none');
            });
        }).change();

        function updateHelpTips() {
            bvp.bindTooltips();
        }

        updateHelpTips();
    });

</asset:script>
<asset:script type="text/javascript">
    var _result = false;
    $(function() {
        $('#deleteButton').on('click', function(e) {
            if (!_result) {
                e.preventDefault();
                bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: ['template'])}', function () {
                    _result = true;
                    $('#deleteButton').click();
                });
            } else {
                return true;
            }
        });
    });
</asset:script>
</body>
</html>
