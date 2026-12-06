
<g:applyLayout name="${grailsApplication.config.getProperty('ala.skin', String)}">
<head>
    <title><cl:pageTitle title="Edit Landing Page ${landingPageInstance?.title}"/></title>
    <g:layoutHead/>
</head>

<body class="admin">

<cl:headerContent hideTitle="${true}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                [link: createLink(controller: 'landingPageAdmin', action: 'index'), label: 'Manage Landing Pages'],
                [link: createLink(controller: 'landingPageAdmin', action: 'edit', id: landingPageInstance.id), label: landingPageInstance.title]
        ]
    %>
    <h1>Landing Page Settings - ${landingPageInstance.title}</h1>
</cl:headerContent>

<div class="container">
    <div class="card">
        <div class="card-body">
            <div class="row">
                <div class="col-md-3">
                    <ul class="list-group">
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'landingPageAdmin', action: 'edit', id: landingPageInstance.id)}"
                                title="General Settings"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'landingPageAdmin', action: 'editImage', id: landingPageInstance.id)}"
                                title="Upload Image"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'landingPageAdmin', action: 'editSelections', id: landingPageInstance.id)}"
                                title="Additional Tags"/>
                    </ul>
                </div>

                <div class="col-md-9">
                    <div class="card subpanel">
                        <div class="card-header text-end pb-2">
                            <h4 class="float-start"><g:pageProperty name="page.pageTitle"/></h4>
                            <g:ifPageProperty name="page.pageDescription">
                                <p class="text-start clear-floats"><small><g:pageProperty name="page.pageDescription"/></small></p>
                            </g:ifPageProperty>

                            <g:ifPageProperty name="page.adminButtonBar">
                                <div class="btn-group">
                                    <g:pageProperty name="page.adminButtonBar"/>
                                </div>
                            </g:ifPageProperty>
                        </div>
                        <div class="card-body">
                            <g:layoutBody/>
                        </div>
                        <g:ifPageProperty name="page.pageFooter">
                            <div class="card-footer bg-light d-flex justify-content-start py-3 g-2">
                                <g:pageProperty name="page.pageFooter"/>
                            </div>
                        </g:ifPageProperty>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</g:applyLayout>