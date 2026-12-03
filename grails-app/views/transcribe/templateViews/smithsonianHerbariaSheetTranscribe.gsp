<%@ page import="au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
<head>
    <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
</head>
<content tag="templateView">
    <div class="container-fluid">
        <div class="row mb-3">
            <div class="col-md-8">
                <div class="card h-100">
                    <div class="card-body">
                        <g:set var="multimedia" value="${taskInstance.multimedia.first()}"/>
                        <g:imageViewer multimedia="${multimedia}" preserveWidthWhenPinned="true" height="630"/>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="row mb-3">
                    <div class="col-md-12">
                        <div class="card">
                            <div class="card-body">
                                <ul class="list-group list-group-flush">
                                    <li class="list-group-item">
                                        <div class="d-flex justify-content-between">
                                            <span class="fw-semibold">Catalogue No.:</span>
                                            <span class="text-end fw-mono">${recordValues?.get(0)?.catalogNumber}</span>
                                        </div>
                                    </li>
                                    <li class="list-group-item">
                                        <div class="d-flex justify-content-between">
                                            <span class="fw-semibold">Taxa:</span>
                                            <span class="text-end">${recordValues?.get(0)?.scientificName}</span>
                                        </div>
                                    </li>
                                    <li class="list-group-item">
                                        <button type="button" class="btn btn-sm btn-outline-secondary btnCopyFromPreviousTask"
                                                href="#task_selector"
                                                style="">Copy from previous task</button>
                                        <cl:helpText style="margin-top: 0.8rem;">
                                            Clicking this button will allow you to select a previously transcribed task to copy values from
                                        </cl:helpText>
                                    </li>
                                </ul>

                                <div style="display: none;">
                                    <div id="task_selector">
                                        <div id="task_selector_content">
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <g:renderFieldCategorySection columns="1" category="${FieldCategory.miscellaneous}" task="${taskInstance}"
                                              recordValues="${recordValues}" title="Museum details" description=""/>

            </div>
        </div>

        <div class="transcribeSection card mb-3">
            <div class="card-body">
                <div class="row">
                    <div class="col-md-6">
                        <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Collection details</span>
                        <cl:hr size="1"/>
                        <g:renderCategoryFieldsColumn columns="1" category="${FieldCategory.collectionEvent}"
                                                      task="${taskInstance}" recordValues="${recordValues}"
                                                      title="Collection details"/>
                    </div>

                    <div class="col-md-6">
                        <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Location details</span>
                        <cl:hr size="1"/>
                        <g:renderCategoryFieldsColumn columns="1" category="${FieldCategory.location}" task="${taskInstance}"
                                                      recordValues="${recordValues}" title="Location details"/>
                    </div>
                </div>
            </div>
        </div>

        <g:renderFieldCategorySection category="${FieldCategory.identification}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Identification"
                                      description="If a label contains information on the name of the organism then record the name and associated information in this section"/>
    </div>
</content>
</g:applyLayout>