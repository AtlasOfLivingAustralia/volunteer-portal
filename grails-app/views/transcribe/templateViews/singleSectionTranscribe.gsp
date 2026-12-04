<%@ page import="au.org.ala.volunteer.FieldType; au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
<head>
    <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
</head>
<content tag="templateView">
    <div class="container-fluid">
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

        <g:set var="columnCount" value="${template.viewParams?.columns ?: 2}"/>
        <g:set var="visibleFields"
               value="${TemplateField.findAllByTemplateAndTypeNotEqual(template, FieldType.hidden, [sort: 'displayOrder', order: 'asc'])}"/>
        <%
            def columns = []
            for (int i = 0; i < columnCount; ++i) {
                columns << [];
            }
            for (int i = 0; i < visibleFields.size(); ++i) {
                def field = visibleFields[i]
                columns[i % columnCount] << field;
            }
        %>
        <div class="row mb-3">
            <div class="col-md-12">
                <div class="card transcribeSection">
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-12">
                                <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Details</span>
                            </div>
                            <cl:hr size="1"/>
                            <g:set var="spanClass" value="${"col-md-${12 / columnCount}"}"/>
                            <g:each in="${columns}" var="column">
                                <div class="${spanClass}">
                                    <g:each in="${column}" var="field">
                                        <g:renderFieldBootstrap tabindex="${field.displayOrder}" field="${field}" recordIdx="${0}"
                                                                recordValues="${recordValues}" task="${taskInstance}" labelClass="col-md-4"
                                                                valueClass="col-md-8"/>
                                    </g:each>
                                </div>
                            </g:each>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</content>

<asset:script>

    $(document).ready(function () {
        $(".tutorialLinks a").each(function (index, element) {
            $(this).addClass("btn btn-sm btn-outline-secondary").attr("target", "tutorialWindow");
        });
    });

</asset:script>

</g:applyLayout>