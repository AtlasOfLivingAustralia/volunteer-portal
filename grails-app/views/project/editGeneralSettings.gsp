<%@ page import="au.org.ala.volunteer.Project" %>
<%@ page import="au.org.ala.volunteer.LabelColour" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-projectSettings"/>
    <asset:stylesheet src="label-autocomplete"/>

    <style>
        #count_message {
          background-color: smoke;
        }

        #shortDescription {
            resize: none;
        }
    </style>

</head>

<body>

<content tag="pageTitle">General Settings</content>
<content tag="adminButtonBar"></content>

<g:form name="updateGeneralSettings" method="post" action="updateGeneralSettings">
    <g:hiddenField name="id" id="projectId" value="${projectInstance?.id}"/>
    <g:hiddenField name="version" value="${projectInstance?.version}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_GENERAL}" />

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="institutionId">Expedition institution</label>
        <g:select class="form-select" name="institutionId" id="institution" from="${institutionList}"
          optionKey="id" required="required"
          value="${projectInstance?.institution?.id}" noSelection="['':'- Select an Institution -']" />

        <div id="institution-link-icon" class="text-muted text-start mt-2">
            <i class="bi bi-house-fill" aria-hidden="true"></i> <a id="institution-link" href="${createLink(controller: 'institution',
                action: 'index', id: projectInstance?.institution?.id)}" target="_blank">Institution Page</a>
        </div>
    </div>

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="name">Expedition name</label>
        <g:textField class="form-control" required="required" name="name" value="${projectInstance.name}"/>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="shortDescription">Short description</label>
        <g:textArea class="form-control" name="shortDescription" maxlength="500" rows="5" value="${projectInstance.shortDescription}" />
        <div class="char-counter">
            <web:badge badge="neutral" class="float-end" id="count_message"></web:badge>
        </div>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="description">Long description</label>
        <g:textArea name="description" class="mce form-control" rows="10" value="${projectInstance?.description}" />
    </div>

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="template">Template</label>
        <select name="template" id="template" required="required" class="form-select">
            <cl:templateSelectOptions currentTemplateId="${projectInstance.template?.id}" templateList="${templates}" />
        </select>

        <div class="btn-group btn-group-sm mt-2 ms-2" role="group" aria-label="Template actions">
            <a class="btn btn-outline-secondary" data-bs-toggle="tooltip" title="Edit selected template" target="_blank"
               href="${createLink(controller: 'template', action: 'edit', id: projectInstance?.template?.id)}" aria-label="Edit selected template">
                <i class="bi bi-pencil-fill" aria-hidden="true"></i>
            </a>
            <a class="btn btn-outline-secondary" data-bs-toggle="tooltip" title="View all templates" target="_blank"
               href="${createLink(controller: 'template', action: 'list')}" aria-label="View all templates">
                <i class="bi bi-list-ul" aria-hidden="true"></i>
            </a>
        </div>
    </div>

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="projectType">Expedition type</label>
        <g:select name="projectType" from="${projectTypes}" value="${projectInstance.projectType?.id}"
                  optionValue="label" optionKey="id" required="required" class="form-select"/>
    </div>

    <div class="multipleTranscriptionsSupport">
        <div class="mb-3">
            <label class="form-label fw-semibold" for="transcriptionsPerTask">Number of Transcriptions</label>
            <g:textField class="form-control" name="transcriptionsPerTask" value="${projectInstance.transcriptionsPerTask}"/>
        </div>

        <div class="mb-3">
            <label class="form-label fw-semibold" for="thresholdMatchingTranscriptions">Threshold Of Matching Transcriptions (Auto Validation)</label>
            <g:textField class="form-control" name="thresholdMatchingTranscriptions" value="${projectInstance.thresholdMatchingTranscriptions}"/>
        </div>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="label">Tags</label>
        <input autocomplete="off" type="text" id="label" class="form-control typeahead"/>

        <div id="labels" class="mt-2">
            <g:each in="${sortedLabels}" var="l">
                <g:set var="labelColourName" value="${l.category.labelColour ?: 'base'}"/>
                <web:badge badge="${labelColourName}" title="${l.category.name}">
                    ${l.value} <i class="bi bi-x-circle-fill delete-label ms-1" data-label-id="${l.id}" aria-hidden="true"></i>
                </web:badge>
            </g:each>
        </div>
    </div>

    <div class="form-check mb-3">
        <g:checkBox name="imageSharingEnabled" class="form-check-input" checked="${projectInstance.imageSharingEnabled}"/>&nbsp;
        <label for="imageSharingEnabled" class="form-label fw-semibold">Enable buttons to share images from this project to social networks</label>
    </div>

    <div class="form-check mb-3">
        <g:checkBox name="harvestableByAla" class="form-check-input" checked="${projectInstance.harvestableByAla}"/>&nbsp;
        <label for="harvestableByAla" class="form-label fw-semibold">Data from this expedition should be harvested by the Atlas of Living Australia</label>
    </div>

    <div class="form-check">
        <g:checkBox name="extractImageExifData" class="form-check-input"
                    checked="${projectInstance.extractImageExifData}"/>&nbsp;
        <label for="extractImageExifData" class="form-label fw-semibold">EXIF data from staged images should be included in project exports</label>
    </div>

    <content tag="pageFooter">
        <g:submitButton name="update" class="save btn btn-primary"
                        onclick="document.updateGeneralSettings.submit();"
                        value="${message(code: 'default.button.update.label', default: 'Update')}"/>
    </content>

</g:form>
<asset:javascript src="label-autocomplete" asset-defer=""/>
<asset:script type="text/javascript">

    function setProjectDefaults() {
       var checkSupportMultipleTransUrl = "${createLink(controller: 'project', action: 'checkTemplateSupportMultiTranscriptions')}";

       var templateId = $('#template').val();
       const projectId = $('#projectId').val();
       $.ajax(checkSupportMultipleTransUrl, {type: 'POST', data: {templateId: templateId, projectId: projectId}}).done(function(data) {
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
    $('#template').change(function (e) {
        setProjectDefaults();
    });

    $('#updateGeneralSettings').submit(function(e) {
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

    jQuery(function($) {
        const baseUrl = "${createLink(controller: 'institution', action: 'index')}";
        const baseBadge = '<web:badge badge="base">{{badge}}</web:badge>';

        labelAutocomplete("#label", "${createLink(controller: 'project', action: 'newLabels', id: projectInstance.id)}", '', function(item) {
            const updateUrl = "${createLink(controller: 'project', action: 'addLabel', id: projectInstance.id)}";
            const labelColour = item.category.labelColour === undefined ? 'base' : item.category.labelColour;
            $.ajax(updateUrl, {type: 'POST', data: { labelId: item.id }})
                .done(function(data) {
                    $(baseBadge)
                        .removeClass("badge--base")
                        .addClass("badge--" + labelColour  )
                        .attr("title", item.category.name)
                        .text(item.value)
                        .append(
                        $( "<i>" )
                            .attr("data-label-id", item.id)
                            .attr("title", "Remove label")
                            .attr("role", "img")
                            .attr("aria-label", "Remove label")
                            .addClass("bi")
                            .addClass("bi-x-circle-fill")
                            .addClass("delete-label")
                        )
                        .appendTo(
                            $( "#labels" )
                        );
                    $("#label").val("");
                })
                .fail(function() { alert("Couldn't add label")});
            return null;
        });

        function onDeleteClick(e) {
            var deleteUrl = "${createLink(controller: 'project', action: 'removeLabel', id: projectInstance.id)}";
        //    showSpinner();
            $.ajax(deleteUrl, {type: 'POST', data: { labelId: e.target.dataset.labelId }})
                .done(function (data) {
                    var t = $(e.target);
                    var p = t.parent("span");
                    p.remove();
                })
                .fail(function() { alert("Couldn't remove label")});
                //.always(hideSpinner);
        }

        $('#labels').on('click', 'span.badge i.delete-label', onDeleteClick);

        var shortDescMax = 500;
        $('#count_message').html($('#shortDescription').val().length + ' / ' + shortDescMax );

        $('#shortDescription').keyup(function() {
            var text_length = $('#shortDescription').val().length;
            $('#count_message').html(text_length + ' / ' + shortDescMax);
        });

        function hydrateTooltips() {
            var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'))
            var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
                return new bootstrap.Tooltip(tooltipTriggerEl)
            })
        }
        hydrateTooltips();
    });
</asset:script>
</body>
</html>
