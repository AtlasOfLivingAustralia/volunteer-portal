<%@ page import="au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
    <head>
        <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
    </head>
<content tag="templateView">
    <div class="container-fluid">
        <div class="form-condensed">
            <div class="row mb-3">
                <div class="col-md-12">
                    <div>
                        <g:set var="multimedia" value="${taskInstance.multimedia.first()}"/>
                        <g:imageViewer multimedia="${multimedia}"/>
                    </div>
                </div>
            </div>

            <div class="row mb-3">
                <div class="col-12">
                    <ul class="list-group list-group-flush-sm list-group-horizontal-md">
                        <li class="list-group-item flex-fill">
                            <div class="d-flex justify-content-between">
                                <span class="fw-semibold">Institution:</span>
                                <span class="ms-2 text-end">${taskInstance?.project?.featuredOwner}</span>
                            </div>
                        </li>
                        <li class="list-group-item flex-fill">
                            <div class="d-flex justify-content-between">
                                <span class="fw-semibold">Project:</span>
                                <span class="ms-2 text-end">${taskInstance?.project?.name}</span>
                            </div>
                        </li>
                        <li class="list-group-item flex-fill">
                            <div class="d-flex justify-content-between">
                                <span class="fw-semibold">Catalog Number:</span>
                                <span class="ms-2 fw-mono text-end">${recordValues?.get(0)?.catalogNumber}</span>
                            </div>
                        </li>
                        <li class="list-group-item flex-fill">
                            <div class="d-flex justify-content-between">
                                <span class="fw-semibold">Taxa:</span>
                                <span class="ms-2 text-end">${recordValues?.get(0)?.scientificName}</span>
                            </div>
                        </li>
                    </ul>
                </div>
            </div>

            <div class="card mb-3 transcribeSection">
                <div class="card-body">
                    <div class="row">
                        <div class="col-12 col-lg-4">
                            <div class="row">
                                <div class="col-md-12">
                                    <div class="form-group me-4">
                                        <g:set var="allTextField"
                                               value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                                        <span class="float-end">
%{--                                            <g:fieldHelp field="${allTextField}" placement="left"/>--}%
                                            <cl:helpText>
                                                ${allTextField?.helpText ?: "Transcribe all text as it appears in the labels"}
                                            </cl:helpText>
                                        </span>
                                        <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. ${allTextField?.label ?: "Transcribe All Text"}</span>
                                        <cl:hr size="1"/>
                                        <g:textArea class="form-control mb-2" validationRule="${allTextField?.validationRule}"
                                                    name="recordValues.0.occurrenceRemarks"
                                                    value="${recordValues?.get(0)?.occurrenceRemarks}"
                                                    id="recordValues.0.occurrenceRemarks" rows="12" cols="42"/>
                                        <div class="btn-group btn-group-sm" role="group">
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

                            <div class="row">
                                <div class="col-md-10">
                                    <button type="button" class="btn btn-sm btn-outline-secondary btnCopyFromPreviousTask" href="#task_selector"
                                            style="">Copy values from a previous task</button>
                                </div>

                                <div class="col-md-2">
                                    <cl:helpText placement="left">
                                        Clicking this button will allow you to select a previously transcribed task to copy values from
                                    </cl:helpText>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 col-lg-4">
                            <div class="row">
                                <div class="col-12">
                                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Collection Location</span>
                                    <cl:hr size="1"/>
                                    <g:renderCategoryFieldsColumn category="${FieldCategory.location}" task="${taskInstance}"
                                                                  recordValues="${recordValues}" title="Collection Location"/>
                                </div>
                            </div>
                        </div>
                        <div class="col-12 col-lg-4">
                            <div class="row">
                                <div class="col-12">
                                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Miscellaneous</span>
                                    <cl:hr size="1"/>
                                    <g:renderCategoryFieldsColumn category="${FieldCategory.miscellaneous}" task="${taskInstance}"
                                                                  recordValues="${recordValues}" title="Miscellaneous Event"/>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</content>
<asset:script type="text/javascript">

    $(document).ready(function () {
        $(".tutorialLinks a").each(function (index, element) {
            $(this).addClass("btn btn-sm btn-outline-secondary").attr("target", "tutorialWindow");
        });
    });

</asset:script>

</g:applyLayout>