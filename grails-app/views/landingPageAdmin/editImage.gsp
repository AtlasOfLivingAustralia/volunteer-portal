<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-landingPage"/>
    <g:set var="entityName" value="${message(code: 'landingPage.label', default: 'Landing Page')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
</head>

<body>

<content tag="pageTitle">Upload Image</content>

<div class="row">

    <g:uploadForm controller="landingPageAdmin" action="uploadImage" name="uploadImageForm" method="post">
        <g:hiddenField name="id" value="${landingPageInstance.id}" />
        <g:hiddenField name="actionParam" value="save-hero" />

        <div class="mb-3 text-center">
            <g:if test="${landingPageInstance.landingPageImage}">
                <div class="thumbnail display-inline-block">
                    <img class="img-fluid"
                         src="${grailsApplication.config.getProperty('server.url', String)}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/landingPage/${landingPageInstance.landingPageImage}"/>
                </div>
                <div class="text-muted small">
                    Image Attribution: ${landingPageInstance.imageAttribution ? landingPageInstance.imageAttribution : 'None - please add attribution text if required.'}
                </div>
            </g:if>
        </div>
        <div class="mb-3">
            <label class="form-label fw-semibold" for="heroImage">Upload Hero Image</label>
            <input id="heroImage" class="form-control" name="heroImage" type="file" accept="image/jpeg,image/png"/>
        </div>

        <content tag="pageFooter">
            <g:submitButton name="save-hero" class="save-hero btn btn-primary"
                            value="${message(code: 'default.button.upload.label', default: 'Save Hero Image')}"/>
            <g:if test="${landingPageInstance.landingPageImage}">
                <g:submitButton name="clear-hero" class="clear-hero btn btn-outline-danger ms-1"
                                value="${message(code: 'default.button.reset.label', default: 'Remove Image')}"/>
            </g:if>
        </content>

    </g:uploadForm>

</div>
<asset:script defer="true">

    document.addEventListener('DOMContentLoaded', function () {
        const uploadForm = document.uploadImageForm;
        const saveButton = document.querySelector('#save-hero');
        const clearButton = document.querySelector('#clear-hero');

        saveButton.addEventListener('click', function () {
            uploadForm.actionParam.value = 'save-hero';
            uploadForm.submit();
        });

        clearButton.addEventListener('click', function () {
            uploadForm.actionParam.value = 'clear-hero';
            uploadForm.submit();
        });
    });

</asset:script>
</body>
</html>
