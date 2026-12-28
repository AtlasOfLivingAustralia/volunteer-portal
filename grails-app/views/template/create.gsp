<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="templates">
    <g:set var="entityName" value="${message(code: 'template.label', default: 'Template')}"/>
    <title><cl:pageTitle title="${message(code: 'default.create.label', args: [entityName])}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.create.label', args: [entityName])}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: 'Manage Templates')]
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

<cl:globalErrors bean="${templateInstance}"/>

<div id="create-template">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Fill out the details below to create a template.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form action="save">
        <div class="row g-4">
            <div class="col-12 d-flex flex-column">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} details</h2>
                    <div class="card-body">
                        <div class="mb-3">
                            <label for="name" class="form-label fw-semibold"><g:message code="template.name.label" default="Name"/><web:requiredStar/></label>
                            <g:textField name="name" class="form-control ${hasErrors(bean: templateInstance, field: 'name', 'is-invalid')}" maxlength="200" required="required" value="${templateInstance?.name}"/>
                            <cl:fieldError bean="${templateInstance}" field="name"/>
                        </div>

                        <div class="mb-3">
                            <label for="viewName" class="form-label fw-semibold"><g:message code="template.viewName.label" default="View Name"/></label>
                            <g:if test="${availableViews}">
                                <g:select from="${availableViews}" name="viewName" class="form-select ${hasErrors(bean: templateInstance, field: 'viewName', 'is-invalid')}"
                                          value="${templateInstance?.viewName}"/>
                            </g:if>
                            <g:else>
                                <g:textField name="viewName" class="form-control ${hasErrors(bean: templateInstance, field: 'viewName', 'is-invalid')}" value="${templateInstance?.viewName}"/>
                            </g:else>
                            <cl:fieldError bean="${templateInstance}" field="viewName"/>
                        </div>
                    </div>
                </section>
            </div>
        </div>
        <div class="d-flex align-items-center gap-3 mt-4">
            <g:submitButton name="create" class="btn btn-primary px-4"
                            value="${message(code: 'default.button.create.label', default: 'Create')}"/>
        </div>
    </g:form>
</div>
</body>
</html>
