<%@ page import="org.springframework.validation.FieldError" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'project.name.label', default: 'Expedition')}"/>
    <title><g:message code="default.create.label" args="[entityName]"/></title>
    <asset:stylesheet src="bootstrap-colorpicker"/>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.create.label', args: [entityName])}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage projects')]
        ]
    %>
</cl:headerContent>

<g:hasErrors bean="${projectInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: projectInstance, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Expedition could not be updated', args: [entityName, projectInstance?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Expedition. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>


<div id="create-project" class="container">
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Details</h4>
            <div class="card-subtitle text-muted small mt-2 mb-0">
                <p>
                    Fill out the following details for your new Expedition. Once you have created your expedition,
                    you will be able to customise it with extra options, such as:
                </p>

                <ul>
                    <li>Expedition and background images</li>
                    <li>Map information</li>
                    <li>Picklists</li>
                    <li>Tutorial information</li>
                </ul>
                <p>
                    * denotes required information.
                </p>
            </div>
        </div>

        <g:form action="save">
            <div class="card-body">
                <div class="row g-2">
                    <div class="mb-3 form-group required">
                        <label class="form-label fw-semibold" for="institutionId">Expedition institution</label>
                        <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                  optionKey="id" value="${params?.institutionId}" noSelection="['':'- Select an Institution -']" required="required" />

                        <div id="institution-link-icon" class="mt-2 text-muted text-start">
                            <i class="bi bi-house-fill" aria-hidden="true"></i> <a id="institution-link" href="${createLink(controller: 'institution',
                                action: 'index', id: params?.institutionId)}" target="_blank">Institution Page</a>
                        </div>
                    </div>

                    <div class="mb-3 form-group required">
                        <label class="form-label fw-semibold" for="name">Expedition name</label>
                        <g:textField class="form-control" name="name" value="${params?.name}" required="required"/>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold" for="shortDescription">Short description</label>
                        <g:textField class="form-control" name="shortDescription" value="${params?.shortDescription}" />
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold" for="description">Long description</label>
                            <g:textArea name="description" class="mce form-control" value="${params?.description}" rows="10" />
                    </div>

                    <div class="mb-3 form-group required">
                        <label class="form-label fw-semibold" for="template">Template</label>
                        <g:select name="template" from="${[]}" id="template" required="required"
                                  class="form-select" value="${params?.template}" noSelection="['':'- Select a Template -']"/>
                    </div>

                    <div class="mb-3 form-group required">
                        <label class="form-label fw-semibold" for="projectType">Expedition type</label>
                        <g:select name="projectType" from="${projectTypes}" optionValue="label" optionKey="id"
                                  class="form-select"  value="${params?.projectType}" noSelection="['':'- Select a Project type -']" required="required"/>
                    </div>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start gap-2 py-3">
                <g:submitButton name="create" class="save btn btn-primary"
                                value="${message(code: 'default.button.create.label', default: 'Create')}"/>
            </div>
        </g:form>
    </div>
</div>
<asset:javascript src="tinymce-simple" asset-defer="" />
<asset:script type="text/javascript">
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
    });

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