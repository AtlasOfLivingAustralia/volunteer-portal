<%@ page import="au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
<head>
    <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
    <style>
        .fontSizeButton {
            line-height: 18px !important;
        }
        #journalPageButtons {
            margin-bottom:5px;
        }
    </style>
</head>
<content tag="templateView">
    <div class="container-fluid">
        <div class="row mb-3">
            <div class="col-md-12">
                <div class="btn-toolbar" id="journalPageButtons">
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

                    <div class="btn-group btn-group-sm float-end ms-3">
                        <button type="button" class="btn btn-sm btn-outline-secondary fontSizeButton" title="Small sized fonts"
                                style="font-size: 12px">A</button>
                        <button type="button" class="btn btn-sm btn-outline-secondary fontSizeButton" title="Medium sized fonts"
                                style="font-size: 15px">A</button>
                        <button type="button" class="btn btn-sm btn-outline-secondary fontSizeButton" title="Large sized fonts"
                                style="font-size: 18px">A</button>
                    </div>
                </div>
            </div>
        </div>

        <div class="row mb-3">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-body">
                    <g:each in="${taskInstance.multimedia}" var="multimedia" status="i">
                        <g:if test="${!multimedia.mimeType || multimedia.mimeType.startsWith('image/')}">
                            <g:imageViewer multimedia="${multimedia}"/>
                        </g:if>
                    </g:each>
                    </div>
                </div>
            </div>
        </div>

        <g:set var="numberOfTextRows" value="12"/>

        <g:if test="${taskInstance.project.template?.viewParams?.doublePage == 'true'}">
            <div class="row mb-3">
                <div id="leftPage" class="col-md-6 page">
                    <div class="card">
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-12">
                                    <g:set var="allTextField"
                                           value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Transcribe all text from the left hand page into this box as it appears</span>
                                    <cl:helpText placement="left">
                                        ${allTextField?.helpText ?: "Transcribe all text as it appears on the page"}
                                    </cl:helpText>
                                    <button class="btn btn-outline-secondary btn-sm float-end textAreaResizeButton" style="margin-bottom: 3px" aria-label="Expand or collapse text area"><i
                                            class="bi bi-arrows-expand" aria-hidden="true"></i></button>
                                </div>
                                <div class="col-md-12">
                                    <g:textArea class="form-control occurrenceRemarks" name="recordValues.0.occurrenceRemarks"
                                        value="${recordValues?.get(0)?.occurrenceRemarks}" id="recordValues.0.occurrenceRemarks"
                                        rows="${numberOfTextRows}" cols="42"/>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div id="rightPage" class="col-md-6 page">
                    <div class="card">
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-12">
                                    <g:set var="allTextField"
                                           value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Transcribe all text from the right hand page into this box as it appears</span>
                                    <cl:helpText placement="left">
                                        ${allTextField?.helpText ?: "Transcribe all text as it appears on the page"}
                                    </cl:helpText>
                                    <button class="btn btn-outline-secondary btn-sm float-end textAreaResizeButton" style="margin-bottom: 3px" aria-label="Expand or collapse text area"><i
                                            class="bi bi-arrows-expand" aria-hidden="true"></i></button>
                                </div>

                                <div class="col-md-12">
                                    <g:textArea class="form-control occurrenceRemarks" name="recordValues.1.occurrenceRemarks"
                                        value="${recordValues?.get(1)?.occurrenceRemarks}" id="recordValues.1.occurrenceRemarks"
                                        rows="${numberOfTextRows}" cols="42"/>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </g:if>
        <g:else>
            <div class="row mb-3">
                <div class="col-md-12">
                    <div class="card">
                        <div class="card-body">
                            <div class="row">
                                <g:set var="allTextField"
                                       value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                                <div class="col-md-12">
                                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. ${allTextField?.label ?: "Transcribe All Text"}</span>
                                    <cl:helpText placement="left">
                                        ${allTextField?.helpText ?: "Transcribe all text as it appears on the page"}
                                    </cl:helpText>
                                </div>
                                <div class="col-md-12">
                                    <g:textArea class="form-control occurrenceRemarks" name="recordValues.0.occurrenceRemarks"
                                            value="${recordValues?.get(0)?.occurrenceRemarks}" id="recordValues.0.occurrenceRemarks"
                                            rows="${numberOfTextRows}" cols="42"/>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </g:else>

        <g:if test="${taskInstance.project.template?.viewParams?.hideNames != 'true'}">
            <div class="fields row transcribeSection mb-3">
                <div class="col-md-12">
                    <div class="card">
                        <div class="card-body">
                            <div class="row transcribeSectionHeader">
                                <div class="col-md-12">
                                    <span class="transcribeSectionHeaderLabel"><g:sectionNumber />.  ${taskInstance.project.template?.viewParams?.transcribeSectionHeader ?: g.message(code: 'fieldNoteBookTranscribe.transcribeSectionHeader.default', default:  'Where a species or common name appears in the text please enter any relevant information into the fields below')}</span>
                                    <a style="float:right" class="closeSectionLink" href="#">Shrink</a>
                                </div>
                            </div>

                            <div class="transcribeSectionBody">
                                <g:set var="entriesField"
                                       value="${TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.individualCount, template)}"/>
                                <g:if test="${isPreview && !entriesField}">
                                    <div class="alert alert-danger">
                                        This template view (fieldNoteBookTranscribe) requires the <strong>individualCount</strong> field to be configured.
                                    </div>
                                </g:if>
                                <g:set var="fieldList"
                                       value="${TemplateField.findAllByCategoryAndTemplate(FieldCategory.dataset, template, [sort: 'displayOrder'])}"/>
                                <g:render template="/transcribe/dynamicDatasetRows"
                                          model="${[recordValues: recordValues, fieldList: fieldList, entriesField: entriesField]}"/>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </g:if>
    </div>
</content>

<asset:script type="text/javascript">
    $(document).ready(function () {
        $(".fontSizeButton").click(function (e) {
            e.preventDefault();
            var fontSize = $(this).css("font-size");
            $(".row .occurrenceRemarks, #observationFields input, #observationFields textarea").css("font-size", fontSize).css("line-height", fontSize);
        });

        $(".textAreaResizeButton").click(function (e) {
            e.preventDefault();
            var page = $(this).closest(".page");
            var otherPage;


            if (page.attr("id") == "leftPage") {
                otherPage = $("#rightPage");
            } else {
                otherPage = $("#leftPage");
            }

            var smallWidth = 1;

            var shrunkClass = "col-md-" + smallWidth.toString();
            var expandedClass = "col-md-" + (12 - smallWidth).toString();

            if (page.hasClass("col-md-6")) {
                page.removeClass("col-md-6");
                page.addClass(expandedClass);
                otherPage.removeClass("col-md-6");
                otherPage.removeClass(expandedClass);
                otherPage.addClass(shrunkClass);
                page.find(".textAreaResizeButton").html('<span class="bi bi-arrows-collapse" aria-hidden="true"></span>');
            } else if (page.hasClass(shrunkClass)) {
                page.removeClass(shrunkClass);
                page.addClass(expandedClass);
                otherPage.removeClass(expandedClass);
                otherPage.addClass(shrunkClass);
                page.find(".textAreaResizeButton").html('<span class="bi bi-arrows-collapse" aria-hidden="true"></span>');
                otherPage.find(".textAreaResizeButton").html('<span class="bi bi-arrows-expand" aria-hidden="true"></span>');
            } else {
                page.removeClass(expandedClass);
                page.removeClass(shrunkClass);
                page.addClass("col-md-6");
                otherPage.removeClass(shrunkClass);
                otherPage.removeClass(expandedClass);
                otherPage.addClass("col-md-6");
                page.find(".textAreaResizeButton").html('<span class="bi bi-arrows-expand" aria-hidden="true"></span>');
                otherPage.find(".textAreaResizeButton").html('<span class="bi bi-arrows-expand" aria-hidden="true"></span>');
                page.find(".transcribeSectionHeaderLabel").css("display", "inline");
                otherPage.find(".transcribeSectionHeaderLabel").css("display", "inline");
            }

            page.find("textarea").css("width", "");
            otherPage.find("textarea").css("width", "");

            $("." + shrunkClass).find(".transcribeSectionHeaderLabel").css("display", "none");
            $("." + expandedClass).find(".transcribeSectionHeaderLabel").css("display", "inline");
        });

    });

</asset:script>
</g:applyLayout>