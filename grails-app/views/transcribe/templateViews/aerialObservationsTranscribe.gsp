<%@ page import="au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
    <head>
        <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
    </head>
    <content tag="templateView">
        <div class="container-fluid">
            <div class="row mb-3">
                <div class="col-md-12">
                    <span id="journalPageButtons">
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
                    </span>
                </div>
            </div>

            <div class="row mb-3">
                <div class="col-md-12">
                    <div class="card">
                        <div class="card-body">
                            <g:each in="${taskInstance.multimedia}" var="multimedia" status="i">
                                <g:if test="${!multimedia.mimeType || multimedia.mimeType.startsWith('image/')}">
                                    <g:imageViewer multimedia="${multimedia}" hideControls="${true}"/>
                                </g:if>
                            </g:each>
                        </div>
                    </div>
                </div>
            </div>

            <g:renderFieldCategorySection category="${FieldCategory.identification}" task="${taskInstance}"
                                              recordValues="${recordValues}" renderHeaderTitle="false" title="Identification"
                                              description="Observations Transcribe Identification"/>

            <g:set var="entriesField"
                   value="${TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.sightingCount, template)}"/>
            <g:set var="fieldList"
                   value="${TemplateField.findAllByCategoryAndTemplate(FieldCategory.dataset, template, [sort: 'displayOrder'])}"/>
            <div class="card transcribeSection mb-3">
                <div class="card-body">
                    <g:render template="/transcribe/dynamicDatasetRows"
                              model="${[recordValues: recordValues, fieldList: fieldList, entriesField: entriesField]}"/>
                </div>
            </div>

        </div>
    </content>
</g:applyLayout>