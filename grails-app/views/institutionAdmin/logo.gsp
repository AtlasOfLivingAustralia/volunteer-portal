<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="institutions">
    <title><cl:pageTitle title="Institution Logo - ${institutionInstance.name}"/></title>
</head>

<body>
<cl:adminHeaderContent title="Institution Settings" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'institutionAdmin', action: 'index'), label: message(code: 'default.institutions.label', default: 'Manage Institutions')],
                [link: createLink(controller: 'institutionAdmin', action: 'edit', id: institutionInstance.id), label: institutionInstance.name]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${institutionInstance.name}</h1>
        </div>
    </div>
    <g:render template="/institutionAdmin/settingsTabs"
              model="[institutionInstance: institutionInstance, activeTab: 'logo']"/>
</cl:adminHeaderContent>

<div id="institution-logo">
    <g:form name="uploadLogoImageForm" action="uploadInstitutionImage" method="post" enctype="multipart/form-data">
        <g:hiddenField name="id" value="${institutionInstance.id}"/>
        <g:hiddenField name="imageType" value="logo"/>
        <div class="row g-4">
            <div class="col-xl-8">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Current logo</h2>
                    <div class="card-body text-center">
                        <div class="thumbnail display-inline-block">
                            <img class="img-fluid" src="<cl:institutionLogoUrl id="${institutionInstance.id}"/>"
                                 alt="${institutionInstance.name} logo"/>
                        </div>
                    </div>
                </section>
            </div>

            <div class="col-xl-4">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Upload logo</h2>
                    <div class="card-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="imagefile">Upload logo</label>
                            <input type="file" class="form-control" id="imagefile" name="imagefile" accept="image/jpeg,image/png" aria-describedby="institutionLogoHelp"/>
                            <div class="form-text text-muted" id="institutionLogoHelp">Choose a JPEG or PNG image.</div>
                            <blockquote class="small mb-0">
                                <i class="bi bi-info-lg me-1" aria-hidden="true"></i> For best results a centered square image between <strong>150px to 200px</strong>
                                is recommended. The logo will appear in the list of institutions, as well as on the institution index
                                (home) page.
                            </blockquote>
                        </div>
                    </div>
                </section>
            </div>
        </div>
        <div class="d-flex align-items-center gap-2 mt-4">
            <button type="submit" class="btn btn-primary px-4">Upload logo</button>
            <cl:ifInstitutionHasLogo institution="${institutionInstance}">
                <a href="${createLink(action: 'clearLogoImage', id: institutionInstance.id)}"
                   class="btn btn-outline-danger">Clear logo</a>
            </cl:ifInstitutionHasLogo>
        </div>
    </g:form>
</div>
</body>
</html>
