<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-institutionSettings"/>
    <title><cl:pageTitle title="Institution Logo"/></title>
</head>

<body>
    <content tag="pageTitle">Logo</content>

    <div id="institution-logo" role="main">
        <div class="text-center">
            <div class="thumbnail display-inline-block">
                <img class="img-fluid" src="<cl:institutionLogoUrl id="${institutionInstance.id}"/>"
                     alt="${institutionInstance.name} logo"/>
            </div>
        </div>

        <g:form name="uploadLogoImageForm" action="uploadInstitutionImage" method="post" enctype="multipart/form-data">
            <g:hiddenField name="id" value="${institutionInstance.id}"/>
            <g:hiddenField name="imageType" value="logo"/>
            <div class="mb-3">
                <label class="form-label fw-semibold" for="imagefile">Upload logo</label>
                <input type="file" class="form-control" id="imagefile" name="imagefile" accept="image/jpeg,image/png" aria-describedby="institutionLogoHelp"/>
                <div class="form-text text-muted" id="institutionLogoHelp">Choose a JPEG or PNG image.</div>
                <blockquote class="small">
                    <i class="bi bi-info-lg me-1"></i> For best results a centered square image between <strong>150px to 200px</strong>
                    is recommended. The logo will appear in the list of institutions, as well as on the institution index
                    (home) page.
                </blockquote>
            </div>
        </g:form>
    </div>

    <content tag="pageFooter">
        <button type="submit" class="btn btn-primary" form="uploadLogoImageForm">Upload logo</button>
        <cl:ifInstitutionHasLogo institution="${institutionInstance}">
            <a href="${createLink(action: 'clearLogoImage', id: institutionInstance.id)}"
               class="btn btn-outline-danger ms-2">Clear logo</a>
        </cl:ifInstitutionHasLogo>
    </content>
</body>
</html>
