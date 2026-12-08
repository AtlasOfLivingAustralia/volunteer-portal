<%@ page import="au.org.ala.volunteer.Project" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="admin.label" default="Administration"/></title>
</head>

<body class="admin">

<cl:headerContent title="Change setting value - ${settingDefinition.key}" crumbLabel="Edit Setting" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                [link: createLink(controller: 'setting', action: 'index'), label: 'Advanced Settings']
        ]
    %>
</cl:headerContent>

<div class="container">
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Edit Setting</h4>
            <p class="card-subtitle text-muted small mb-0">
                Edit the value for this configuration setting.
            </p>
            <blockquote class="card-subtitle text-muted small mt-2 quote mb-0">
                <i class="bi bi-info-lg me-2" aria-hidden="true"></i>This is an application configuration setting. Changing this value may have unintended consequences. Please ensure you understand the implications of changing this value before saving.
            </blockquote>
        </div>

        <div class="card-body">
            <div class="row">
                <div class="mb-3">
                    <label class="form-label">Setting Description</label>
                    <p class="form-control">${settingDefinition?.description}</p>
                </div>

                <div class="mb-3">
                    <label class="form-label">Default value</label>
                    <p class="form-control">${settingDefinition?.defaultValue}</p>
                </div>

                <div class="mb-3">
                    <g:form action="saveSetting">
                        <label class="form-label" for="settingValue">Current value</label>
                        <g:hiddenField name="settingKey" value="${settingDefinition?.key}"/>
                        <g:textArea class="form-control" name="settingValue" value="${currentValue}" rows="20"/>
                    </g:form>
                    <button class="btn btn-outline-danger mt-2" id="reset-value" type="button">Reset to default value</button>
                </div>
            </div>
        </div>
        <div class="card-footer bg-light d-flex justify-content-start py-3 g-2">
            <g:submitButton class="btn btn-primary save-setting" name="Save">Save</g:submitButton>
            <a href="${createLink(controller: 'setting', action: 'index')}" class="btn btn-secondary ms-2">Cancel</a>
        </div>
    </div>
</div>

<asset:script type="text/javascript" asset-defer="">
    $(function() {
        $('#reset-value').on('click', function(e) {
            e.preventDefault();
            bvp.confirm('Are you sure you want to reset this setting to its default value?', function() {
                $("[name='settingValue']").val("${settingDefinition?.defaultValue}");
            });
        });

        $('.save-setting').on('click', function(e) {
            e.preventDefault();
            bvp.confirm('Are you sure you want to save this setting value?', function() {
                $('form').submit();
            });
        });
    });
</asset:script>


</body>
</html>
