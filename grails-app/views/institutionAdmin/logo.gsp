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
        <div class="alert alert-info">
            For best results a centered square image between <strong>200px and 150px</strong> for width and height
            is recommended. The logo will appear in the list of institutions, as well as on the institution index
            (home) page.
        </div>

        <div class="text-center">
            <div class="thumbnail display-inline-block">
                <img class="img-fluid" src="<cl:institutionLogoUrl id="${institutionInstance.id}"/>"
                     alt="${institutionInstance.name} logo"/>
            </div>

            <div>
                <button class="btn btn-sm btn-secondary" type="button" id="btnUploadLogoImage">Upload logo</button>
                <cl:ifInstitutionHasLogo institution="${institutionInstance}">
                    <a href="${createLink(action: 'clearLogoImage', id: institutionInstance.id)}"
                       class="btn btn-sm btn-outline-danger">Clear logo</a>
                </cl:ifInstitutionHasLogo>
            </div>
        </div>
    </div>

    <asset:script>
        $(function() {
            $("#btnUploadLogoImage").click(function(e) {
                e.preventDefault();
                bvp.showModal({
                    url: "${createLink(action: 'uploadLogoImageFragment', id: institutionInstance.id)}",
                    title: "Upload institution logo"
                });
            });
        });
    </asset:script>
</body>
</html>
