<%@ page import="au.org.ala.volunteer.FieldType; au.org.ala.volunteer.DarwinCoreField; au.org.ala.volunteer.TemplateField" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="templates">
    <g:set var="entityName" value="${message(code: 'templateField.label', default: 'Template Field')}"/>
    <title><cl:pageTitle title="${message(code: 'default.edit.label', args: [entityName])}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.edit.label', args: [entityName])} - ${templateFieldInstance.fieldType}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: 'Manage Templates')],
                [link: createLink(controller: 'template', action: 'edit', id: templateFieldInstance.template.id), label: message(code: 'default.edit.label', args: ['Template'])],
                [link: createLink(controller: 'template', action: 'manageFields', id: templateFieldInstance.template.id), label: 'Manage Template Fields']
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.edit.label', args: [entityName])} - ${templateFieldInstance.fieldType}</h1>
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

<cl:globalErrors bean="${templateFieldInstance}"/>

<div id="edit-template-field">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Edit the details and validation settings for this template field below.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form method="post">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Template Field details</h2>
            <g:hiddenField name="id" value="${templateFieldInstance?.id}"/>
            <g:hiddenField name="version" value="${templateFieldInstance?.version}"/>

            <div class="card-body">
                <div class="form-group required mb-3">
                    <label class="form-label fw-semibold" for="fieldType"><g:message code="templateField.fieldType.label"
                                                                                     default="Darwin Core Field"/></label>
                    <g:select name="fieldType" class="form-select ${hasErrors(bean: templateFieldInstance, field: 'fieldType', 'is-invalid')}"
                                noSelection="['null': ' - Select a field type -']"
                              from="${DarwinCoreField?.values()?.sort { it.name() }}"
                              keys="${DarwinCoreField?.values()*.name()?.sort { it }}"
                              value="${templateFieldInstance?.fieldType?.name()}" required="required"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="fieldType"/>
                </div>

                <div class="mb-3">
                    <label for="fieldTypeClassifier" class="form-label fw-semibold"><g:message code="templateField.fieldTypeClassifier.label"
                                                                                               default="Classifier"/></label>
                    <cl:helpText><g:message code="field.classifier.help" default="Distinguishes multiple fields with the same type but only works on select templates"/></cl:helpText>
                    <g:textField class="form-control ${hasErrors(bean: templateFieldInstance, field: 'fieldTypeClassifier', 'is-invalid')}"
                                 name="fieldTypeClassifier" value="${templateFieldInstance?.fieldTypeClassifier}"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="fieldTypeClassifier"/>
                </div>

                <div class="mb-3">
                    <label for="label" class="form-label fw-semibold"><g:message code="templateField.label.label" default="Label"/></label>
                    <g:textField class="form-control ${hasErrors(bean: templateFieldInstance, field: 'label', 'is-invalid')}"
                                 name="label" value="${templateFieldInstance?.label}"/>
                    <div class="form-text">Leave label blank for the default DwC label</div>
                    <cl:fieldError bean="${templateFieldInstance}" field="label"/>
                </div>

                <div class="form-group required mb-3">
                    <label for="category" class="form-label fw-semibold"><g:message code="templateField.category.label" default="Category"/></label>
                    <g:select class="form-select ${hasErrors(bean: templateFieldInstance, field: 'category', 'is-invalid')}"
                              name="category" from="${au.org.ala.volunteer.FieldCategory?.values()}"
                              keys="${au.org.ala.volunteer.FieldCategory?.values()*.name()}"
                              value="${templateFieldInstance?.category?.name()}"
                              noSelection="['null': ' - Select a category -']" required="required"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="category"/>
                </div>

                <div class="form-group required mb-3">
                    <label for="type" class="form-label fw-semibold"><g:message code="templateField.type.label" default="Type"/></label>
                    <g:select class="form-select ${hasErrors(bean: templateFieldInstance, field: 'type', 'is-invalid')}" name="type" from="${FieldType?.values()}"
                              keys="${FieldType?.values()*.name()}"
                              value="${templateFieldInstance?.type?.name()}"
                              noSelection="['null': ' - Select a type -']" required="required"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="type"/>
                </div>

                <div class="mb-3">
                    <label for="defaultValue" class="form-label fw-semibold"><g:message code="templateField.defaultValue.label"
                                                                                        default="Default Value"/></label>
                    <g:textField class="form-control ${hasErrors(bean: templateFieldInstance, field: 'defaultValue', 'is-invalid')}" name="defaultValue"
                                 maxlength="200" value="${templateFieldInstance?.defaultValue}"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="defaultValue"/>
                </div>

                <div class="mb-3">
                    <div class="form-check">
                        <g:checkBox class="form-check-input ${hasErrors(bean: templateFieldInstance, field: 'mandatory', 'is-invalid')}" name="mandatory" value="${templateFieldInstance?.mandatory}"/>
                        <label for="mandatory" class="form-label fw-semibold"><g:message code="templateField.mandatory.label" default="Mandatory"/></label>
                        <cl:fieldError bean="${templateFieldInstance}" field="mandatory"/>
                    </div>
                </div>

                <div class="mb-3">
                    <div class="form-check">
                        <g:checkBox class="form-check-input ${hasErrors(bean: templateFieldInstance, field: 'multiValue', 'is-invalid')}" name="multiValue" value="${templateFieldInstance?.multiValue}"/>
                        <label for="multiValue" class="form-label fw-semibold"><g:message code="templateField.multiValue.label" default="Multi Value"/></label>
                        <cl:fieldError bean="${templateFieldInstance}" field="multiValue"/>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="helpText" class="form-label fw-semibold"><g:message code="templateField.helpText.label" default="Help Text"/></label>
                    <g:textArea class="form-control ${hasErrors(bean: templateFieldInstance, field: 'helpText', 'is-invalid')}" name="helpText" rows="4" value="${templateFieldInstance?.helpText}"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="helpText"/>
                </div>

                <div class="mb-3">
                    <label for="validationRule" class="form-label fw-semibold"><g:message code="templateField.validationRule.label" default="Validation Rule"/></label>
                    <g:select name="validationRule" class="form-select ${hasErrors(bean: templateFieldInstance, field: 'validationRule', 'is-invalid')}"
                              noSelection="['null': ' - Select a validation rule -']"
                              from="${validationRules}"
                              value="${templateFieldInstance.validationRule}"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="validationRule"/>
                </div>

                <div class="mb-3">
                    <label for="displayOrder" class="form-label fw-semibold"><g:message code="templateField.displayOrder.label" default="Display Order"/></label>
                    <g:textField class="form-control ${hasErrors(bean: templateFieldInstance, field: 'displayOrder', 'is-invalid')}"
                                 name="displayOrder"
                                 value="${fieldValue(bean: templateFieldInstance, field: 'displayOrder')}"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="displayOrder"/>
                </div>

                <div class="mb-3">
                    <label for="layoutClass" class="form-label fw-semibold"><g:message code="templateField.layoutClass.label" default="Layout Class"/></label>
                    <g:textField class="form-control ${hasErrors(bean: templateFieldInstance, field: 'layoutClass', 'is-invalid')}" name="layoutClass"
                                 value="${fieldValue(bean: templateFieldInstance, field: 'layoutClass')}"/>
                    <cl:fieldError bean="${templateFieldInstance}" field="layoutClass"/>
                </div>

                <!-- Read-Only Audit Metadata -->
                <div class="row g-3 pt-2 border-top mt-3">
                <div class="col-md-6">
                    <label class="form-label fw-semibold text-muted small mb-1">Template</label>
                    <div class="fw-medium text-dark">
                        <span class="text-muted">${templateFieldInstance?.template?.name}</span>
                    </div>
                </div>
                </div>
            </div>

            <div class="card-footer bg-body-tertiary d-flex justify-content-start py-3 gap-2">
                <g:actionSubmit class="btn btn-primary save" action="update" id="${templateFieldInstance?.id}"
                                value="${message(code: 'default.button.update.label', default: 'Update')}"/>
                <a href="${createLink(controller: 'template', action: 'manageFields', id: templateFieldInstance?.template?.id)}" class="btn btn-secondary">Cancel</a>
                <g:actionSubmit class="btn btn-danger delete ms-5" action="delete"
                                value="${message(code: 'default.button.delete.label', default: 'Delete')}"/>
            </div>
        </section>
    </g:form>
</div>

<asset:script type="text/javascript">
    // Bind tooltips when document is ready (non-jQuery):
    bvp.bindTooltips();

    $(function() {
        let deleteConfirmed = false;
        $('.delete').click(function(e) {
            if (deleteConfirmed) {
                return true;
            }
            e.preventDefault();
            const self = this;
            bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: ['field'])}', function() {
                deleteConfirmed = true;
                $(self).click();
            });
        });
    });
</asset:script>

</body>
</html>
