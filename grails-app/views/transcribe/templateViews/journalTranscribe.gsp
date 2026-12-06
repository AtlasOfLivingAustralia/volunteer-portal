<%@ page import="au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
    <head>
        <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
    </head>
<content tag="templateView">
<div class="container-fluid">

    <div class="mb-3" id="journalPageButtons">
        <div class="btn-group btn-group-sm">
            <button type="button" class="btn btn-sm btn-outline-secondary" id="showPreviousJournalPage"
                    title="displays page in new window" ${prevTask ? '' : 'disabled="true"'}>
                <i class="bi bi-arrow-left" aria-hidden="true"></i> Show previous journal page
            </button>
            <button type="button" class="btn btn-sm btn-outline-secondary" id="showNextJournalPage"
                    title="displays page in new window" ${nextTask ? '' : 'disabled="true"'}>
                Show next journal page <i class="bi bi-arrow-right" aria-hidden="true"></i>
            </button>
            <button type="button" class="btn btn-sm btn-outline-secondary" id="rotateImage"
                    title="Rotate the page 180 degrees">
                Rotate <i class="bi bi-arrow-clockwise" aria-hidden="true"></i>
            </button>
        </div>
    </div>

    <div class="card mb-3">
        <div class="card-body">
            <g:each in="${taskInstance.multimedia}" var="multimedia" status="i">
                <g:if test="${!multimedia.mimeType || multimedia.mimeType.startsWith('image/')}">
                    <g:imageViewer multimedia="${multimedia}"/>
                </g:if>
            </g:each>
        </div>
    </div>

    <g:set var="entriesField"
           value="${TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.individualCount, template)}"/>
    <g:if test="${isPreview && !entriesField}">
        <div class="alert alert-danger">
            This template view (journalTranscribe) requires the <strong>individualCount</strong> field to be configured.
        </div>
    </g:if>

    <g:set var="fieldList"
           value="${TemplateField.findAllByCategoryAndTemplate(FieldCategory.dataset, template, [sort: 'displayOrder'])}"/>
    <g:set var="viewParams" value="${taskInstance.project.template?.viewParams}"/>
    <g:set var="numberOfTextRows" value="${12}"/>



    <div class="card mb-3 transcribeSection">
        <div class="card-body">
            <div class="row transcribeSectionHeader">
                <div class="col-md-12">
                    <g:set var="allTextField"
                           value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. ${allTextField?.label ?: "Transcribe All Text"}</span>
                    <cl:helpText placement="left">
                        ${allTextField?.helpText ?: "Transcribe all text as it appears on the page"}
                    </cl:helpText>
                    <a style="float:right" class="closeSectionLink" href="#">Shrink</a>
                </div>
            </div>

            <div class="transcribeSectionBody">
                <g:textArea class="form-control" name="recordValues.0.occurrenceRemarks"
                            value="${recordValues?.get(0)?.occurrenceRemarks}" id="recordValues.0.occurrenceRemarks"
                            rows="${numberOfTextRows}" cols="42"/>
            </div>
        </div>
    </div>

    <div class="card mb-3 transcribeSection">
        <div class="card-body">
            <div class="row transcribeSectionHeader">
                <div class="col-md-12">
                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />.  For each entry on the field note, please transcribe information into the following fields.</span>
                    <a style="float:right" class="closeSectionLink" href="#">Shrink</a>
                </div>
            </div>

            <div class="transcribeSectionBody">
                <g:render template="/transcribe/dynamicDatasetRows"
                          model="${[recordValues: recordValues, fieldList: fieldList, entriesField: entriesField]}"/>
            </div>
        </div>
    </div>

</div>
</content>
</g:applyLayout>