
<g:applyLayout name="${grailsApplication.config.getProperty('ala.skin', String)}">
<head>
    <title><cl:pageTitle title="Edit Institution ${institutionInstance?.name}"/></title>
    <g:layoutHead/>
</head>

<body class="admin">

<cl:headerContent hideTitle="true" title="${institutionInstance.name}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                [link: createLink(controller: 'institutionAdmin', action: 'index'), label: 'Manage Institutions'] //,
                //[link: createLink(controller: 'institutionAdmin', action: 'edit', id: institutionInstance.id), label: institutionInstance.name]
        ]

        if (institutionInstance?.isApproved) {
            pageScope.crumbs
                    .add([link: createLink(controller: 'institutionAdmin', action: 'edit', id: institutionInstance.id), label: institutionInstance.name])
        } else {
            pageScope.crumbs
                    .add([link: createLink(controller: 'institutionAdmin', action: 'applications'), label: "Institution Applications"])
        }
    %>
    <h1>Institution <g:if test="${institutionInstance?.isApproved}">Settings</g:if><g:else>Application</g:else> - ${institutionInstance.name}</h1>
</cl:headerContent>

<div class="container">
    <div class="card">
        <div class="card-body">
            <div class="row">
                <div class="col-md-3">
                    <ul class="list-group">
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'institutionAdmin', action: 'edit', id: institutionInstance.id)}"
                                title="General Settings"/>
                        <g:if test="${institutionInstance?.isApproved}">
                            <cl:settingsMenuItem
                                    href="${createLink(controller: 'institutionAdmin', action: 'logo', id: institutionInstance.id)}"
                                    title="Logo"/>
                        </g:if>
                    </ul>
                </div>

                <div class="col-md-9">
                    <div class="card subpanel">
                        <div class="card-header text-end">
                            <h4 class="float-start"><g:pageProperty name="page.pageTitle"/></h4>

                            <div class="btn-group">
                                <g:pageProperty name="page.adminButtonBar"/>
                            </div>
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