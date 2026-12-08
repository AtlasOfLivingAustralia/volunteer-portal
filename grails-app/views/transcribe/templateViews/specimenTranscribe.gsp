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
                        <g:imageViewer multimedia="${multimedia}"/>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card mb-3">
                    <div class="card-body">
                        <div id="institutionLogo"></div>

                        <div class="transcribeSectionHeaderLabel">Specimen Information</div>
                        <ul class="list-group list-group-flush mb-2">
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Institution:</span>
                                    <span id="institutionCode" class="text-end">${recordValues?.get(0)?.institutionCode}</span>
                                </div>
                            </li>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Expedition:</span>
                                    <span class="text-end">${taskInstance?.project?.name}</span>
                                </div>
                            </li>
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
                            <g:hiddenField name="recordValues.0.basisOfRecord" class="basisOfRecord"
                                           id="recordValues.0.basisOfRecord"
                                           value="${recordValues?.get(0)?.basisOfRecord ?: TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.basisOfRecord, template)?.defaultValue}"/>
                        </ul>

                        <div class="mb-3">
                            <button type="button" class="btn btn-sm btn-outline-secondary btnCopyFromPreviousTask" href="#task_selector"
                                    style="">Copy values from a previous task</button>
                            <cl:helpText customStyle="margin-top: 0.3rem;">
                                Clicking this button will allow you to select a previously transcribed task to copy values from
                            </cl:helpText>
                        </div>

                        <div style="display: none;">
                            <div id="task_selector">
                                <div id="task_selector_content">
                                </div>
                            </div>
                        </div>

                    </div>
                </div>

                <div class="card mb-3">
                    <div class="card-body">
                        <g:set var="allTextField"
                               value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                        <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. ${allTextField?.label ?: "Transcribe All Text"}</span> <br />
                        <i class="bi bi-info-lg ms-2 me-1" aria-hidden="true"></i> Record exactly what appears in the labels so we have a searchable reference for them
                        <cl:helpText>
                            ${allTextField?.helpText ?: "Transcribe all text as it appears in the labels"}
                        </cl:helpText>
                        <g:textArea class="mt-2 col-md-12" name="recordValues.0.occurrenceRemarks"
                                    value="${recordValues?.get(0)?.occurrenceRemarks}" id="recordValues.0.occurrenceRemarks"
                                    rows="6" cols="42"/>
                        <div class="btn-group btn-group-sm mt-2" role="group" aria-label="Insert symbols">
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&deg;"
                                    title="Insert a degree symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#39;"
                                    title="Insert an apostrophe (minutes) symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&quot;"
                                    title="Insert a quote (seconds) symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#x2642;"
                                    title="Insert the male gender symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#x2640;"
                                    title="Insert the female gender symbol"></button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <g:renderFieldCategorySection category="${FieldCategory.collectionEvent}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Collection Event"
                                      description="This records information directly from the label about when, where and by whom the specimen was collected. Only fill in fields for which information appears in the labels"/>

        <g:renderFieldCategorySection category="${FieldCategory.location}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Interpreted Location"
                                      description="Use the mapping tool before attempting to enter values manually">
            <button type="button" class="btn btn-sm btn-outline-secondary" id="btnGeolocate">
                <asset:image src="digivol-map-marker.svg" class="btn-icon-svg" alt=""/> Mapping tool
            </button>
        </g:renderFieldCategorySection>

        <g:renderFieldCategorySection category="${FieldCategory.miscellaneous}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Miscellaneous"
                                      description="This section is for a range of fields. Many labels will not contain information for any or all of these fields."/>

        <g:renderFieldCategorySection category="${FieldCategory.identification}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Identification"
                                      description="If a label contains information on the name of the organism then record the name and associated information in this section"/>
    </div>
</content>
</g:applyLayout>