<%@ page import="org.springframework.validation.FieldError" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin">
    <meta name="admin-nav" content="expedition-create">
    <g:set var="entityName" value="${message(code: 'project.name.label', default: 'Expedition')}"/>
    <title><cl:pageTitle title="${g.message(code: "default.create.label", args: [entityName])}" /></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.create.label', args: [entityName])}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage projects')]
        ]
    %>

    <!-- Header & Quick Actions -->
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.create.label', args: [entityName])}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i data-dc-tpl="19" class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

%{--<g:hasErrors bean="${projectInstance}">--}%
%{--    <g:render template="/common/notificationAlert"--}%
%{--              model="[attachedBean: projectInstance, style: 'danger', initiallyVisible: true,--}%
%{--                      alertTitle: message(code: 'default.not.updated.message', default: 'Expedition could not be updated', args: [entityName, projectInstance?.name]),--}%
%{--                      alertDescription: message(code: 'default.alert.description.error',--}%
%{--                              default: 'There were errors with saving your Expedition. Please review the errors below and try again.', args: [entityName])]"/>--}%
%{--</g:hasErrors>--}%

<cl:globalErrors bean="${projectInstance}"/>


<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>This page is for creating a new expedition. Fill out the following details for your new Expedition. Once you have created your expedition,
                you will be able to customise it with extra options, such as:</p>
                <dl class="row mb-0">
                    <dt class="col-sm-3">Expedition and background images</dt>
                    <dd class="col-sm-9">Customise your expedition with expedition and background images.</dd>
                    <dt class="col-sm-3">Map information</dt>
                    <dd class="col-sm-9">Provide map information for your expedition.</dd>
                    <dt class="col-sm-3">Picklists</dt>
                    <dd class="col-sm-9">Define picklists for your expedition's transcription form.</dd>
                    <dt class="col-sm-3">Tutorial information</dt>
                    <dd class="col-sm-9">Specify tutorial information for your expedition.</dd>
                </dl>
                <p>
                    * denotes required information.
                </p>
            </div>
        </div>
    </div>

    <g:form action="save">
        <div class="row g-4">
            <div class="col-xl-8 d-flex flex-column gap-4">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Expedition details</h2>
                    <div class="card-body">
                        <div class="mb-3">
                            <div class="d-flex justify-content-between">
                                <label class="form-label fw-semibold" for="institutionId">Expedition institution<web:requiredStar/></label>
                                <g:set var="institutionLink" value="${createLink(controller: 'institution', action: 'index', id: params?.institutionId)}"/>
                                <a id="institution-link" class="small text-decoration-none" href="${params?.institutionId ? institutionLink : '#'}" target="_blank">
                                    <i class="bi bi-house-fill me-1" aria-hidden="true"></i>Institution Page
                                </a>
                            </div>
                            <g:select class="form-select ${cl.hasError(bean: projectInstance, field: 'institution')}"
                                      name="institutionId" id="institutionId" from="${institutionList}"
                                      optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" required="required" />
                            <cl:fieldError bean="${projectInstance}" field="institution"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="name">Expedition name<web:requiredStar/></label>
                            <g:textField class="form-control" name="name" value="${params?.name}" required="required"/>
                        </div>

                        <div class="mb-3">
                            <div class="d-flex justify-content-between align-items-baseline">
                                <label class="form-label fw-semibold" for="shortDescription">Short description</label>
                                <span class="small text-body-secondary tnum"><span id="count_message">0 / 500</span></span>
                            </div>
%{--                            <g:textField class="form-control" name="shortDescription" value="${params?.shortDescription}" />--}%
                            <g:textArea name="shortDescription"
                                        class="form-control ${cl.hasError(bean: projectInstance, field: 'shortDescription')}"
                                        value="${params?.shortDescription}" rows="7" />
                            <cl:fieldError bean="${projectInstance}" field="shortDescription"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="description">Long description</label>
                            <g:textArea name="description" class="mce form-control" value="${params?.description}" rows="15" />
                        </div>
                    </div>
                </section>
            </div>
            <div class="col-xl-4 d-flex flex-column gap-4">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Transcription</h2>
                    <div class="card-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="template">Template<web:requiredStar/></label>
                            <g:select name="template" from="${[]}" id="template" required="required"
                                      class="form-select ${cl.hasError(bean: projectInstance, field: 'template')}"
                                      value="${params?.template}" noSelection="['':'- Select a Template -']"/>
                            <cl:fieldError bean="${projectInstance}" field="template"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="projectType">Expedition type<web:requiredStar/></label>
                            <g:select name="projectType" from="${projectTypes}" optionValue="label" optionKey="id"
                                      class="form-select ${cl.hasError(bean: projectInstance, field: 'projectType')}"
                                      value="${params?.projectType}" noSelection="['':'- Select a Project type -']" required="required"/>
                            <cl:fieldError bean="${projectInstance}" field="projectType"/>
                        </div>
                    </div>
                </section>
            </div>
        </div>

        <!-- Submit button -->
        <div class="d-flex align-items-center gap-3 mt-4">
            <button type="submit" class="btn btn-primary px-4">Create</button>
        </div>

    </g:form>

%{--    <div class="card shadow-sm mb-4">--}%
%{--        <g:form action="save">--}%
%{--            <div class="card-body">--}%
%{--                <div class="row g-2">--}%
%{--                    <div class="mb-3 form-group required">--}%
%{--                        <label class="form-label fw-semibold" for="institutionId">Expedition institution</label>--}%
%{--                        <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"--}%
%{--                                  optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" required="required" />--}%

%{--                        <div id="institution-link-icon" class="mt-2 text-muted text-start">--}%
%{--                            <i class="bi bi-house-fill" aria-hidden="true"></i> <a id="institution-link" href="${createLink(controller: 'institution',--}%
%{--                                action: 'index', id: params?.institutionId)}" target="_blank">Institution Page</a>--}%
%{--                        </div>--}%
%{--                    </div>--}%

%{--                    <div class="mb-3 form-group required">--}%
%{--                        <label class="form-label fw-semibold" for="name">Expedition name</label>--}%
%{--                        <g:textField class="form-control" name="name" value="${params?.name}" required="required"/>--}%
%{--                    </div>--}%

%{--                    <div class="mb-3">--}%
%{--                        <label class="form-label fw-semibold" for="shortDescription">Short description</label>--}%
%{--                        <g:textField class="form-control" name="shortDescription" value="${params?.shortDescription}" />--}%
%{--                    </div>--}%

%{--                    <div class="mb-3">--}%
%{--                        <label class="form-label fw-semibold" for="description">Long description</label>--}%
%{--                            <g:textArea name="description" class="mce form-control" value="${params?.description}" rows="10" />--}%
%{--                    </div>--}%

%{--                    <div class="mb-3 form-group required">--}%
%{--                        <label class="form-label fw-semibold" for="template">Template</label>--}%
%{--                        <g:select name="template" from="${[]}" id="template" required="required"--}%
%{--                                  class="form-select" value="${params?.template}" noSelection="['':'- Select a Template -']"/>--}%
%{--                    </div>--}%

%{--                    <div class="mb-3 form-group required">--}%
%{--                        <label class="form-label fw-semibold" for="projectType">Expedition type</label>--}%
%{--                        <g:select name="projectType" from="${projectTypes}" optionValue="label" optionKey="id"--}%
%{--                                  class="form-select"  value="${params?.projectType}" noSelection="['':'- Select a Project type -']" required="required"/>--}%
%{--                    </div>--}%
%{--                </div>--}%
%{--            </div>--}%
%{--            <div class="card-footer bg-light d-flex justify-content-start gap-2 py-3">--}%
%{--                <g:submitButton name="create" class="save btn btn-primary"--}%
%{--                                value="${message(code: 'default.button.create.label', default: 'Create')}"/>--}%
%{--            </div>--}%
%{--        </g:form>--}%
%{--    </div>--}%
</div>

<asset:javascript src="tinymce-simple" asset-defer="" />
<asset:script type="text/javascript">
    let validForm = true;

    $(document).ready(function() {
        function loadTemplatesOnError() {
            const templateId = ${(params?.institutionId ?: 0)};
            if (templateId > 0) {
                // Update institution Home page link
                updateInstitutionLink(templateId);
                getTemplatesForInstitution(templateId);
            }
        }

        loadTemplatesOnError();

        function updateInstitutionLink(institutionId) {
            // Update institution Home page link
            let url = "${createLink(controller: 'institution', action: 'index')}";
            url = url + "/" + institutionId;
            $('#institution-link').attr('href', url);
        }

        $('#institutionId').change(function() {
            // Update institution Home page link
            updateInstitutionLink(this.value);

            // Update Template select list
            getTemplatesForInstitution(this.value);
        });

        countCharacters();

        $('#shortDescription').keyup(function() {
            // const text_length = $('#shortDescription').val().length;
            // $('#count_message').html(text_length + ' / ' + shortDescMax);
            countCharacters();
        });
    });

    function countCharacters() {
        const shortDescMax = 500;
        const text_length = $('#shortDescription').val().length;

        $('#count_message').html(text_length + ' / ' + shortDescMax );

        if (text_length > shortDescMax) {
            $('#count_message').addClass('text-danger');
            validForm = false;
        } else {
            $('#count_message').removeClass('text-danger');
            validForm = true;
        }
    }

    function getTemplatesForInstitution(institutionId) {
        //console.log(institutionId);
        const url = "${createLink(controller: 'template', action: 'templatesForInstitution')}/" + institutionId;
        //console.log(url);
        $.get({
            url: url,
            dataType: 'json'
        }).done(function(data) {
            //console.log(data)
            buildTemplateSelect(data);
        });
    }

    function buildTemplateSelect(data) {
        const selectedTemplate = ${(params?.template ?: 0)};
        let templateList = "";
        const noSelection = '<option value>- Select a Template -</option>';
        let currentCategory = "";
        $.each(data, function(idx, t) {
            // console.log(t);
            if (currentCategory !== t.category) {
                if (templateList.length > 0) templateList += '</optGroup>';
                templateList += "<optgroup label='" + getTemplateCategory(t.category) + "'>";
                currentCategory = t.category;
            }

            templateList += "<option value='" + t.template.id + "'" + (selectedTemplate === t.template.id ? " selected='selected'" : "") +
                ">" + t.template.name + (t.template.isHidden ? ' (HIDDEN)' : '') + "</option>";

        });
        $('#template').empty()
            .append(noSelection + templateList);
    }

    function getTemplateCategory(categoryCode) {
        let category = "";
        switch (categoryCode) {
            case 'c1': category = "Global Templates";
                break;
            case 'c2': category = "Hidden Templates";
                break;
            case 'c4': category = "Unassigned Templates (templates not assigned to an expedition)";
                break;
            default: category = "Available Templates";
        }
        return category;
    }
</asset:script>
</body>
</html>