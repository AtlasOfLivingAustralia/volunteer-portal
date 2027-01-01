<%@ page import="org.springframework.validation.FieldError; au.org.ala.volunteer.InstitutionMessage" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="messages">
    <g:set var="entityName" value="${message(code: 'institutionMessage.default.label', default: 'Institution Message')}"/>
    <title><cl:pageTitle title="${g.message(code: "default.new.label", args: [entityName], default:"Create Institution Message")}" /></title>
    <asset:javascript src="bvp-select.js" asset-defer="" />
    <link href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.bootstrap5.min.css">
    <script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>
    <g:set var="disableEdit" value="${false}"/>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.new.label', args: [entityName])}" hideTitle="true">
    <%
        def institution = (params.institution ?: 0) as int
        pageScope.crumbs = [
                [link: (institution > 0 ? createLink(controller: 'institutionMessage', params: [institution: institution]) :
                        createLink(controller: 'institutionMessage')),
                    label: message(code: 'institutionMessage.list.label', default: 'Institution Messages')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.new.label', args: [entityName])}</h1>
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
<div id="create-institution">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                Fill out the message details and select recipients. Messages are sent only after approval by DigiVol administrators.
            </div>
        </div>
    </div>
    <g:form action="save">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} Details</h2>
            <div class="card-body">
                <g:render template="form"/>
                <div class="form-text">Creating this message does not send it immediately. Messages must be approved by DigiVol administrators before they are sent.</div>
            </div>
        </section>
        <div class="d-flex align-items-center gap-3 mt-4">
            <g:submitButton name="create" class="save btn btn-primary px-4"
                            value="${message(code: 'default.button.create.label', default: 'Create')}"/>
            <a href="${createLink(controller: 'institutionMessage', action: 'index', params: [institution: params.institution])}" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </g:form>
</div>

<asset:javascript src="institution-message-recipient.js" asset-defer="" />
<asset:script type="text/javascript">
$(document).ready(function () {
    const params = new URLSearchParams(window.location.search);
    const institutionId = $('.institution').val();

    const initialRecipientType = (function () {
    <g:if test="${params.projectId}">
        $('.institution').val(${institutionId});
        $('.recipient-type').val("${InstitutionMessage.RECIPIENT_TYPE_PROJECT}");
        return "${InstitutionMessage.RECIPIENT_TYPE_PROJECT}";
    </g:if>
    <g:else>
        if (params.get('institution')) {
            $('.institution').val(params.get('institution'));
        }
        return "${institutionMessageInstance?.getRecipientType() ?: InstitutionMessage.RECIPIENT_TYPE_USER}";
    </g:else>
    })();

    const selectedProjectIds = (function () {
        const fromQuery = params.get('projectId');
        if (fromQuery) return fromQuery.split(',').map(function (v) { return v.trim(); }).filter(function (v) { return v && v !== "0"; });
        const fromServer = "${(institutionMessageInstance?.getRecipientProjectList()) ? institutionMessageInstance.getRecipientProjectList()*.id.join(',') : ''}";
        return fromServer ? fromServer.split(',').map(function (v) { return v.trim(); }).filter(function (v) { return v && v !== "0"; }) : [];
    })();

    InstitutionMessageRecipient.init({
        recipientSelector:      "#recipient",
        recipientContainerSelector: "#recipient-container",
        recipientTypeSelector:  ".recipient-type",
        institutionSelector:    ".institution",
        loadingSelector:        ".loading-recipient",
        initialRecipientType:   initialRecipientType,
        selectedUserId:         ${(institutionMessageInstance?.getRecipientUser()?.id ?: 0)},
        selectedProjectIds:     selectedProjectIds,
        includeOptOut:          true,
        isApproved:             false,
        urls: {
            users: function () {
                return "${createLink(controller: 'institutionAdmin', action: 'getUsersForInstitution')}/" + $('.institution').val();
            },
            projects: function () {
                return "${createLink(controller: 'institutionAdmin', action: 'getActiveProjectsForInstitution')}/" + $('.institution').val();
            }
        }
    });
});
</asset:script>

</body>
</html>
