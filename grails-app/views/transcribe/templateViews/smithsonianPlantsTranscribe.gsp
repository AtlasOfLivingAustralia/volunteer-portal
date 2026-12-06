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
                <div class="card">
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
                        <ul class="list-group list-group-flush mb-3">
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Institution:</span>
                                    <span class="text-end" id="institutionCode">${recordValues?.get(0)?.institutionCode}</span>
                                </div>
                            </li>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Project:</span>
                                    <span class="text-end">${taskInstance?.project?.name}</span>
                                </div>
                            </li>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Catalogue No.:</span>
                                    <span class="fw-mono text-end">${recordValues?.get(0)?.catalogNumber}</span>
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
                            <button type="button" class="btn btn-sm btn-outline-secondary btnCopyFromPreviousTask"
                                    href="#task_selector"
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
                        <div class="mb-1">
                            <g:set var="allTextField"
                                   value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                            <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. ${allTextField?.label ?: "Transcribe All Text"}</span><br/>
                            <i class="bi bi-info-lg ms-2 me-1" aria-hidden="true"></i> Record exactly what appears in the labels so we have a searchable reference for them
                            <cl:helpText>
                                ${allTextField?.helpText ?: "Transcribe all text as it appears in the labels"}
                            </cl:helpText>
                        </div>
                        <g:textArea class="col-md-12 form-control mb-2" name="recordValues.0.occurrenceRemarks"
                                    value="${recordValues?.get(0)?.occurrenceRemarks}" id="recordValues.0.occurrenceRemarks"
                                    rows="6" cols="42"/>
                        <div class="btn-group btn-group-sm" role="group">
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&deg;"
                                    title="Insert a degree symbol" style="min-width: 32px;"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#39;"
                                    title="Insert an apostrophe (minutes) symbol" style="min-width: 32px;"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&quot;"
                                    title="Insert a quote (seconds) symbol" style="min-width: 32px;"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#x2642;"
                                    title="Insert the male gender symbol" style="min-width: 32px;"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#x2640;"
                                    title="Insert the female gender symbol" style="min-width: 32px;"></button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="card mb-3 transcribeSection">
            <div class="card-body">
                <div class="row transcribeSectionHeader">
                    <div class="col-md-12">
                        <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Collection Event</span> <i class="bi bi-info-lg ms-2 me-1" aria-hidden="true"></i> A collecting event is a unique combination of who (collector), when (date) and where (locality) a specimen was collected
                        <a style="float:right" class="closeSectionLink" href="#">Shrink</a>
                    </div>
                </div>

                <div class="transcribeSectionBody">
                    <div class="row">
                        <div class="col-md-6">
                            <g:renderFieldBootstrap fieldType="${DarwinCoreField.verbatimLocality}"
                                                    recordValues="${recordValues}" task="${taskInstance}" labelClass="col-md-4"
                                                    valueClass="col-md-8"/>
                        </div>

                        <div class="col-md-6">
                            <g:renderFieldBootstrap fieldType="${DarwinCoreField.stateProvince}" recordValues="${recordValues}"
                                                    task="${taskInstance}" labelClass="col-md-4" valueClass="col-md-8"/>
                            <g:renderFieldBootstrap fieldType="${DarwinCoreField.country}" recordValues="${recordValues}"
                                                    task="${taskInstance}" labelClass="col-md-4" valueClass="col-md-8"/>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-2 fw-semibold">
                            ${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.recordedBy)?.label ?: "Collector(s)"}
                        </div>

                        <div class="col-md-10">
                            <div class="row">
                                <g:each in="${0..3}" var="idx">
                                    <div class="col-md-3">
                                        <input type="text" name="recordValues.${idx}.recordedBy" maxlength="200"
                                               class="form-control recordedBy autocomplete" id="recordValues.${idx}.recordedBy"
                                               value="${recordValues[idx]?.recordedBy?.encodeAsHTML()}"/>&nbsp;
                                    <g:hiddenField name="recordValues.${idx}.recordedByID" class="recordedByID"
                                                   id="recordValues.${idx}.recordedByID"
                                                   value="${recordValues[idx]?.recordedByID?.encodeAsHTML()}"/>
                                    </div>
                                </g:each>
                            </div>
                        </div>
                    </div>

                    <g:templateFieldsForCategory category="${FieldCategory.collectionEvent}" task="${taskInstance}"
                                                 recordValues="${recordValues}" labelClass="col-md-4" valueClass="col-md-8"/>

                </div>
            </div>
        </div>

        <g:renderFieldCategorySection category="${FieldCategory.miscellaneous}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Miscellaneous"
                                      description="This section is for a range of fields. Many labels will not contain information for any or all of these fields."/>

        <g:renderFieldCategorySection category="${FieldCategory.identification}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Identification"
                                      description="If a label contains information on the name of the organism then record the name and associated information in this section"/>
    </div>
</content>
</g:applyLayout>