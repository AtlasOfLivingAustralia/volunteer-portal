<g:applyLayout name="${grailsApplication.config.getProperty('ala.skin', String)}">
<head>
    <g:set var="entityName"
           value="${message(code: 'achievementDescription.label', default: 'Achievement Description')}"/>
    <title><g:message code="default.edit.label" args="[entityName]"/></title>
    <g:layoutHead />
</head>

<body class="admin">

<cl:headerContent title="${achievementDescriptionInstance?.name}" hideTitle="true" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                [link: createLink(controller: 'achievementDescription', action: 'index'), label: 'Manage Achievements']
        ]
    %>
    <h1>Achievement Settings - ${achievementDescriptionInstance?.name}</h1>
</cl:headerContent>

<div class="container">
    <div class="card">
        <div class="card-body">
            <div class="row">
                <div class="col-md-3">
                    <ul class="list-group">
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'achievementDescription', action: 'edit', id: achievementDescriptionInstance?.id)}"
                                title="General Settings"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'achievementDescription', action: 'awards', id: achievementDescriptionInstance?.id)}"
                                title="Awards"/>
                        <cl:settingsMenuItem
                                href="${createLink(controller: 'achievementDescription', action: 'editTest', id: achievementDescriptionInstance?.id)}"
                                title="Tester"/>
                    </ul>
                </div>
                <div class="col-md-9">
                    <div class="card subpanel">
                        <div class="admin-card-header card-header text-end">
                            <h4 class="float-start mb-2"><g:pageProperty name="page.pageTitle"/></h4>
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