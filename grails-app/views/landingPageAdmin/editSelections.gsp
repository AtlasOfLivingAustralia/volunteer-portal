<%@ page import="au.org.ala.volunteer.LabelColour" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-landingPage"/>
    <title><g:message code="landingPageAdmin.label" default="Landing Page Configuration"/></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.bootstrap5.min.css">
    <style>
        #landing-page-tag-field .ts-dropdown {
            background-color: var(--bs-body-bg, #fff);
        }
    </style>
</head>

<body class="admin">

<content tag="pageTitle">Additional Tags</content>
<content tag="pageDescription">Add tags to filter/select the types of expeditions you want to appear in this landing page.</content>

<g:form action="saveProjectLabels" method="POST" >
    <g:hiddenField name="id" value="${landingPageInstance?.id}" />
    <g:hiddenField name="labelIds" value="${landingPageInstance.label*.toMap()?.id?.toString().replaceAll("\\[", "").replaceAll("\\]","")}" />

    <div class="row g-2">

        <div class="mb-3">
            <label for="tagCategory" class="form-label fw-semibold">Tag Category</label>
            <g:select name="tagCategory" from="${labelCats}" class="form-select" noSelection="${['all': '--- All Categories ---']}"/>
        </div>

        <div id="landing-page-tag-field" class="mb-3">
            <label for="tag" class="form-label fw-semibold">Tag</label>
            <g:select name="tag" from="${labels}" optionKey="id" class="form-select"
                      optionValue="value" noSelection="${['': 'Select a tag...']}"/>
        </div>

        <div class="mb-3">
            <g:actionSubmit class="save btn btn-primary" action="saveProjectLabels"
                            value="${message(code: 'default.button.save.label', default: 'Add Tag')}"/>
        </div>

    </div>

    <cl:hr/>

    <ul class="list-group list-group-flush">
        <li class="list-group-item d-flex justify-content-between align-items-start">
            <div class="fw-bold">Selected tags:</div>
            <div class="ms-2 ms-auto" id="labels">
                <g:each in="${landingPageInstance.label}" var="l">
                    <g:set var="labelClassName" value="${l.category.labelColour ?: 'base'}"/>
                    <web:badge badge="${labelClassName}"> ${l.category.name}/${l.value} <i class="bi bi-x-circle-fill delete-label pointer" data-label-id="${l.id}" aria-hidden="true"></i> </web:badge>
                </g:each>
                <g:if test="${landingPageInstance.label?.size() == 0}">
                    <span class="text-muted">No tags selected</span>
                </g:if>
            </div>
        </li>
        <li class="list-group-item d-flex justify-content-between align-items-start">
            <div class="fw-bold">No. of projects due to selection:</div>
            <div class="ms-2 ms-auto">
                <span id="projectCount" class="fw-mono">${projectCount ?: 0}</span>
            </div>
        </li>
    </ul>
</g:form>
<asset:javascript src="bvp-select.js" asset-defer="" />
<script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>
<asset:script type="text/javascript" asset-defer="">
    $(function() {
        const tagSelectOptions = {
            create: false,
            persist: false,
            allowEmptyOption: false,
            searchField: ['text']
        };

        bvpSelect.init('#tag', tagSelectOptions);

        $("#tagCategory").change(function() {
            var selectedCategory = $(this).children("option:selected").val();
             $.ajax({
                type: 'GET',
                dataType: 'json',
                cache: false,
                url: '${createLink(controller: "landingPageAdmin", action: "filterLabelCategory")}?category=' + selectedCategory,
                //url: '/landingPageAdmin/filterLabelCategory?category=' + selectedCategory,
                success: function (data) {

                    if (data) {
                        bvpSelect.destroy('#tag');
                        const tagSelect = $('#tag');
                        tagSelect.find('option').not('[value=""]').remove();
                        for (const tag of data) {
                            if (tag.value !== undefined) {
                                tagSelect.append(new Option(tag.value, tag.id));
                            }
                        }
                        tagSelect.val('');
                        bvpSelect.refresh('#tag', tagSelectOptions);
                    }
                },
                error: function (jqXHR, textStatus, errorThrown) {
                    console.log('landingPageAdmin/filterLabelCategory: Error - ' + errorThrown);
                }
            });
        });

        function onDeleteLabelClick (e) {
            e.preventDefault();
            let landingPageId = $('#id').val();
            let labelIdToRemove = e.target.dataset.labelId;

            $.ajax({
                type: 'POST',
                dataType: 'json',
                cache: false,
                url: '${createLink(controller: "landingPageAdmin", action: "deleteLabel")}?selectedLabelId=' + labelIdToRemove + '&landingPageId=' + landingPageId,
                //url: '/landingPageAdmin/deleteLabel?selectedLabelId=' + labelIdToRemove + '&landingPageId=' + landingPageId,
                success: function (data) {
                    // Remove tag
                    let t = $(e.target);
                    let p = t.parent("span");
                    p.remove();
                    // Update project count
                    $('#projectCount').text(data.projectCount);
                },
                error: function (jqXHR, textStatus, errorThrown) {
                    console.log('landingPageAdmin/deleteLabel: Error - ' + errorThrown);
                }
            });
        }

        $('#labels').on('click', 'i.delete-label', onDeleteLabelClick);
    });

</asset:script>

</body>
</html>
