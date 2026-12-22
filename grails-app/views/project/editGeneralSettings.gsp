<%@ page import="au.org.ala.volunteer.Project" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Edit Expedition ${projectInstance.name}"/></title>
    <asset:stylesheet src="label-autocomplete"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.bootstrap5.min.css">
    <style>
        #shortDescription { resize: none; }
    </style>
</head>

<body>
<cl:adminHeaderContent title="Edit Expedition" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage Expeditions')],
                [link: createLink(controller: 'project', action: 'index', id: projectInstance.id), label: projectInstance.name]
        ]
    %>
    <g:render template="/project/settingsHeader" model="[projectInstance: projectInstance]"/>
</cl:adminHeaderContent>

<cl:globalErrors bean="${projectInstance}"/>

<g:form name="updateGeneralSettings" method="post" action="updateGeneralSettings">
    <g:hiddenField name="id" id="projectId" value="${projectInstance.id}"/>
    <g:hiddenField name="version" value="${projectInstance.version}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_GENERAL}"/>

    <div class="row g-4">
        <div class="col-xl-8 d-flex flex-column gap-4">

            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Expedition details</h2>
                <div class="card-body">
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <label class="form-label fw-bold" for="institution">Expedition institution<web:requiredStar/></label>
                            <a id="institution-link" class="small text-decoration-none" target="_blank"
                               href="${createLink(controller: 'institution', action: 'index', id: projectInstance.institution?.id)}">
                                <i class="bi bi-house-fill me-1" aria-hidden="true"></i>Institution Page
                            </a>
                        </div>
                        <g:select class="form-select ${cl.hasError(bean: projectInstance, field: 'institution')}"
                                  name="institutionId" id="institution" from="${institutionList}" optionKey="id"
                                  value="${projectInstance.institution?.id}" noSelection="['':'- Select an Institution -']" required="required"/>
                        <cl:fieldError bean="${projectInstance}" field="institution"/>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-bold" for="name">Expedition name<web:requiredStar/></label>
                        <g:textField class="form-control ${cl.hasError(bean: projectInstance, field: 'name')}"
                                     name="name" value="${projectInstance.name}" required="required"/>
                        <cl:fieldError bean="${projectInstance}" field="name"/>
                    </div>

                    <div class="mb-3">
                        <div class="d-flex justify-content-between align-items-baseline">
                            <label class="form-label fw-bold" for="shortDescription">Short description</label>
                            <span class="small text-muted" id="count_message">0 / 500</span>
                        </div>
                        <g:textArea class="form-control ${cl.hasError(bean: projectInstance, field: 'shortDescription')}"
                                    name="shortDescription" maxlength="500" rows="5" value="${projectInstance.shortDescription}"/>
                        <cl:fieldError bean="${projectInstance}" field="shortDescription"/>
                    </div>

                    <div>
                        <label class="form-label fw-bold" for="description">Long description</label>
                        <g:textArea name="description" class="mce form-control" rows="10" value="${projectInstance.description}"/>
                    </div>
                </div>
            </section>

            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Tags</h2>
                <div class="card-body">
                    <label class="form-label fw-bold" for="label">Add a tag</label>
                    <input autocomplete="off" type="text" id="label" class="form-control typeahead" placeholder="Start typing a tag name"/>

                    <div id="labels" class="d-flex flex-wrap gap-2 mt-2">
                        <g:each in="${sortedLabels}" var="l">
                            <web:badge badge="${l.category.labelColour ?: 'base'}" title="${l.category.name}">
                                ${l.value} <i class="bi bi-x-circle-fill delete-label ms-1" data-label-id="${l.id}" role="img" aria-label="Remove tag"></i>
                            </web:badge>
                        </g:each>
                    </div>
                </div>
            </section>
        </div>

        <div class="col-xl-4 d-flex flex-column gap-4">

            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Transcription</h2>
                <div class="card-body">
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <label class="form-label fw-bold" for="template">Template<web:requiredStar/></label>
                            <span class="small">
                                <a id="template-edit-link" class="text-decoration-none" target="_blank"
                                   href="${createLink(controller: 'template', action: 'edit', id: projectInstance.template?.id)}">Edit</a>
                                <span class="text-muted mx-1" aria-hidden="true">|</span>
                                <a class="text-decoration-none" target="_blank"
                                   href="${createLink(controller: 'template', action: 'list')}">View all</a>
                            </span>
                        </div>
                        <select name="template" id="template" required="required" class="form-select">
                            <cl:templateSelectOptions currentTemplateId="${projectInstance.template?.id}" templateList="${templates}"/>
                        </select>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-bold" for="projectType">Expedition type<web:requiredStar/></label>
                        <g:select name="projectType" from="${projectTypes}" value="${projectInstance.projectType?.id}"
                                  optionValue="label" optionKey="id" required="required" class="form-select"/>
                    </div>

                    <div class="multipleTranscriptionsSupport">
                        <div class="mb-3">
                            <label class="form-label fw-bold" for="transcriptionsPerTask">Number of transcriptions</label>
                            <g:textField class="form-control" name="transcriptionsPerTask" value="${projectInstance.transcriptionsPerTask}"/>
                        </div>

                        <div>
                            <label class="form-label fw-bold" for="thresholdMatchingTranscriptions">Threshold of matching transcriptions</label>
                            <g:textField class="form-control" name="thresholdMatchingTranscriptions"
                                         value="${projectInstance.thresholdMatchingTranscriptions}" aria-describedby="thresholdHelp"/>
                            <div id="thresholdHelp" class="form-text">Used for auto validation. Can't exceed the number of transcriptions.</div>
                        </div>
                    </div>
                </div>
            </section>

            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Sharing and data</h2>
                <div class="card-body d-flex flex-column gap-3">
                    <div class="form-check form-switch">
                        <g:checkBox name="imageSharingEnabled" class="form-check-input" role="switch" checked="${projectInstance.imageSharingEnabled}"/>
                        <label class="form-check-label" for="imageSharingEnabled">Enable buttons to share images from this project to social networks</label>
                    </div>
                    <div class="form-check form-switch">
                        <g:checkBox name="harvestableByAla" class="form-check-input" role="switch" checked="${projectInstance.harvestableByAla}"/>
                        <label class="form-check-label" for="harvestableByAla">Data from this expedition should be harvested by the Atlas of Living Australia</label>
                    </div>
                    <div class="form-check form-switch">
                        <g:checkBox name="extractImageExifData" class="form-check-input" role="switch" checked="${projectInstance.extractImageExifData}"/>
                        <label class="form-check-label" for="extractImageExifData">EXIF data from staged images should be included in project exports</label>
                    </div>
                </div>
            </section>
        </div>
    </div>

    <div class="d-flex align-items-center gap-3 mt-4">
        <button type="submit" class="btn btn-primary px-4">${message(code: 'default.button.update.label', default: 'Update')}</button>
    </div>
</g:form>

<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:javascript src="tinymce-simple" asset-defer=""/>
<asset:javascript src="template-select.js" asset-defer=""/>
<script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>
<asset:script type="text/javascript">

    function setProjectDefaults() {
        var checkSupportMultipleTransUrl = "${createLink(controller: 'project', action: 'checkTemplateSupportMultiTranscriptions')}";
        var templateId = $('#template').val();
        const projectId = $('#projectId').val();
        $.ajax(checkSupportMultipleTransUrl, {type: 'POST', data: {templateId: templateId, projectId: projectId}}).done(function (data) {
            if (data && data.supportMultipleTranscriptions === 'true') {
                if (!$('#transcriptionsPerTask').val()) {
                    $('#transcriptionsPerTask').val('1');
                }
                if (!$('#thresholdMatchingTranscriptions').val()) {
                    $('#thresholdMatchingTranscriptions').val('0');
                }
                $('.multipleTranscriptionsSupport').show();
            } else {
                $('.multipleTranscriptionsSupport').hide();
            }
        });
    }

    setProjectDefaults();

    $('#template').change(function () {
        setProjectDefaults();
        $('#template-edit-link').attr('href', "${createLink(controller: 'template', action: 'edit')}/" + this.value);
    });

    $('#institution').change(function () {
        $('#institution-link').attr('href', "${createLink(controller: 'institution', action: 'index')}/" + this.value);
    });

    $('#updateGeneralSettings').submit(function (e) {
        if ($('.multipleTranscriptionsSupport').is(":visible")) {
            var transcriptionsPerTask = parseInt($('#transcriptionsPerTask').val());
            var thresholdMatchingTranscriptions = parseInt($('#thresholdMatchingTranscriptions').val());
            if ((!transcriptionsPerTask) || (!thresholdMatchingTranscriptions) ||
                (transcriptionsPerTask < 0) || (thresholdMatchingTranscriptions < 0)) {
                bvp.alert("The template supports multiple transcriptions.<br><br> " +
                    "You must enter the number of transcriptions per task (1 or more) and set threshold of matching transcriptions to more than 0 and less than number of transcriptions.");
                e.preventDefault();
            } else if (thresholdMatchingTranscriptions > transcriptionsPerTask) {
                bvp.alert("You must set threshold to more than 0 and less than number of transcriptions per task.");
                e.preventDefault();
            }
        }
    });

    jQuery(function ($) {
        const baseBadge = '<web:badge badge="base">{{badge}}</web:badge>';

        labelAutocomplete("#label", "${createLink(controller: 'project', action: 'newLabels', id: projectInstance.id)}", '', function (item) {
            const updateUrl = "${createLink(controller: 'project', action: 'addLabel', id: projectInstance.id)}";
            const labelColour = item.category.labelColour === undefined ? 'base' : item.category.labelColour;
            $.ajax(updateUrl, {type: 'POST', data: {labelId: item.id}})
                .done(function () {
                    $(baseBadge)
                        .removeClass("badge--base")
                        .addClass("badge--" + labelColour)
                        .attr("title", item.category.name)
                        .text(item.value + ' ')
                        .append(
                            $("<i>")
                                .attr("data-label-id", item.id)
                                .attr("role", "img")
                                .attr("aria-label", "Remove tag")
                                .addClass("bi bi-x-circle-fill delete-label ms-1")
                        )
                        .appendTo($("#labels"));
                    $("#label").val("");
                })
                .fail(function () { alert("Couldn't add label") });
            return null;
        });

        $('#labels').on('click', 'span.badge i.delete-label', function (e) {
            const deleteUrl = "${createLink(controller: 'project', action: 'removeLabel', id: projectInstance.id)}";
            $.ajax(deleteUrl, {type: 'POST', data: {labelId: e.target.dataset.labelId}})
                .done(function () { $(e.target).parent("span").remove(); })
                .fail(function () { alert("Couldn't remove label") });
        });

        const shortDescMax = 500;
        function countCharacters() {
            $('#count_message').text($('#shortDescription').val().length + ' / ' + shortDescMax);
        }
        countCharacters();
        $('#shortDescription').on('input', countCharacters);
    });
</asset:script>
<asset:script type="text/javascript" asset-defer="">
    jQuery(function () {
        initTemplateSelect('#template');
    });
</asset:script>
</body>
</html>
