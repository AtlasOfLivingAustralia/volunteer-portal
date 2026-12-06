<%@ page import="org.grails.web.json.JSONArray; au.org.ala.volunteer.Project" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="admin.label" default="Administration"/></title>

    <asset:script type='text/javascript'>

            $(document).ready(function() {
                $(".btnEditSetting").click(function(e) {
                    e.preventDefault();
                    var key = $(this).parents("tr[settingKey]").attr("settingKey");
                    if (key) {
                        window.location = "${createLink(controller: 'setting', action: 'editSetting')}?settingKey=" + key;
                    }
                });
            });

    </asset:script>
</head>

<body class="admin">

<cl:headerContent title="${message(code: 'default.advancedSettings.label', default: 'Advanced Settings')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin', action: 'index'), label: 'Administration']
        ]
    %>
</cl:headerContent>

<div class="container">
    <div class="card">
        <div class="card-body">
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <th>Key</th>
                            <th><span class="visually-hidden">Help</span></th>
                            <th style="max-width: 500px;">Value</th>
                            <th><span class="visually-hidden">Actions</span></th>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${settings}" var="setting">
                            <tr settingKey="${setting.key}">
                                <td class="text-nowrap fw-mono fs-8">
                                    ${setting.key}
                                </td>
                                <td>
                                    <cl:helpText>
                                        <g:message code="settings.description.${key}" default="${setting.description}"/>
                                    </cl:helpText>
                                </td>
                                <td style="max-width: 500px;" class="text-truncate text-muted">${values[setting] instanceof JSONArray ? values[setting].join(', ') : values[setting]}</td>
                                <td class="text-end"><button class="btn btn-sm btn-light border btnEditSetting" aria-label="Edit setting"><i class="bi bi-pencil-fill" aria-hidden="true"></i></button></td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-header">
            <h5 class="card-title">Test email configuration</h5>
        </div>
        <div class="card-body">
            <div class="row">
                <g:form action="sendTestEmail">
                <div class="form-floating mb-3">
                    <g:textField class="form-control" id="to" value="${grailsApplication.config.getProperty('grails.contact.emailAddress', 'me@test.com')}" name="to"/>
                    <label class="form-label fw-semibold" for="to">Email address</label>
                </div>
                <div class="text-start">
                    <button class="btn btn-secondary" type="submit">Send test email</button>
                </div>
                </g:form>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">

    $(document).ready(function() {
        bvp.bindTooltips();
    });
</asset:script>

</body>
</html>
