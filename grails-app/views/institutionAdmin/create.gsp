<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="institutions">
    <g:set var="entityName" value="${message(code: 'institution.label', default: 'Institution')}"/>
    <g:set var="entry" value="CREATE"/>
    <title><cl:pageTitle title="${message(code: 'default.create.label', args: [entityName])}"/></title>
    <asset:stylesheet src="bootstrap-colorpicker"/>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.create.label', args: [entityName])}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'institutionAdmin'), label: message(code: 'default.institutions.label', default: 'Manage Institutions')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.create.label', args: [entityName])}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<cl:globalErrors bean="${institutionInstance}"/>

<div id="create-institution">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Enter the institution's contact and public details below.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form name="createInstitutionForm" action="save">
        <input type="hidden" name="isApproved" value="true" />
        <g:render template="form" model="[cards: true]"/>
        <div class="d-flex align-items-center gap-3 mt-4">
            <g:submitButton name="create" class="save btn btn-primary px-4"
                            value="${message(code: 'default.button.create.label', default: 'Create')}"/>
        </div>
    </g:form>
</div>
</body>
</html>
