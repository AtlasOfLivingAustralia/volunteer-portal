<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin">
    <meta name="admin-nav" content="tutorials">
    <g:set var="entityName" value="${message(code: 'tutorial.name.label', default: 'Tutorial')}"/>
    <title><cl:pageTitle title="${g.message(code: 'default.create.label', args: [entityName])}" /></title>

    <style>
        #tutorialFile {
            height: calc(1.5em + 14px);
        }
    </style>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.create.label', args: [entityName])}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'tutorials', action: 'manage'), label: message(code: 'tutorial.manage.label', default: 'Manage tutorials')]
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

<g:hasErrors bean="${tutorial}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: tutorial, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Tutorial could not be updated', args: [entityName, tutorial?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Tutorial. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="create-tutorial">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Fill out the details below and upload a PDF to create a tutorial.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form action="save" enctype="multipart/form-data">
        <div class="row g-4">
            <div class="col-12 d-flex flex-column">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} details</h2>
                    <div class="card-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="institutionId">Institution<cl:ifNotSiteAdmin><web:requiredStar/></cl:ifNotSiteAdmin></label>
                            <cl:ifSiteAdmin>
                                <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                          optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" />
                                <div class="form-text text-muted">
                                    Leave institution blank for an Admin, site-wide tutorial. If an Institution is selected, the tutorial will only be available to users from that Institution.
                                </div>
                            </cl:ifSiteAdmin>
                            <cl:ifNotSiteAdmin>
                                <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                          optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" required="required" />
                            </cl:ifNotSiteAdmin>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="name">Tutorial name<web:requiredStar/></label>
                            <g:textField class="form-control" maxlength="130" name="name" id="name" value="${params?.name}" required="required"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="description">Description</label>
                            <g:textField class="form-control" name="description" maxlength="255" id="description" value="${params?.description}" />
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="tutorialFile">Upload Tutorial File<web:requiredStar/></label>
                            <input type="file" class="form-control" name="tutorialFile" id="tutorialFile" required="required" accept="application/pdf,.pdf"/>
                        </div>
                    </div>
                </section>
            </div>
        </div>

        <div class="d-flex align-items-center gap-3 mt-4">
            <g:submitButton name="create" class="save btn btn-primary px-4 tutorial-upload"
                            value="${message(code: 'default.button.create.label', default: 'Save')}"/>
        </div>
    </g:form>
</div>
</body>
</html>