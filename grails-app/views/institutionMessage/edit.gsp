<%@ page import="au.org.ala.volunteer.DateConstants; au.org.ala.volunteer.MessageAudit; org.springframework.validation.FieldError" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="messages">
    <g:set var="entityName" value="${message(code: 'institutionMessage.default.label', default: 'Institution Message')}"/>
    <title><cl:pageTitle title="${g.message(code: "default.edit.label", args: [entityName], default:"Edit Institution Message")}" /></title>
    <asset:javascript src="bvp-select.js" asset-defer="" />
    <link href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/css/tom-select.bootstrap5.min.css">
    <script src="https://cdn.jsdelivr.net/npm/tom-select@2.6.2/dist/js/tom-select.complete.min.js"></script>

    <g:set var="disableEdit" value="${institutionMessageInstance.approved}"/>

    <style type="text/css">
        .message {
            border: 1px solid black;
            padding: 10px 10px 5px 15px;
            background-color: #f3f3f3;
        }
    </style>

</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.edit.label', args: [entityName])}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'institutionMessage', params: [institution: institutionMessageInstance.institution.id]),
                    label: message(code: 'institutionMessage.list.label', default: 'Institution Messages')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.edit.label', args: [entityName])}</h1>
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

<g:hasErrors bean="${institutionMessageInstance}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: institutionMessageInstance, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Institution Message could not be updated', args: [entityName, institutionMessageInstance?.title]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Institution Message. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="create-institution">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                ${institutionMessageInstance.dateSent ? 'Review the message details and recipients below.' : 'Edit the message details and recipients below. Messages must be approved before they are sent.'}
            </div>
        </div>
    </div>
    <g:form action="update">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} Details</h2>
            <div class="card-body">
                <input type="hidden" name="id" value="${institutionMessageInstance.id}" />
                <g:if test="${institutionMessageInstance.dateSent}">
                    <g:render template="review"/>
                </g:if>
                <g:else>
                    <g:render template="form"/>
                </g:else>
            </div>
        </section>
        <g:if test="${!disableEdit}">
            <div class="d-flex align-items-center gap-3 mt-4">
                <g:submitButton name="update" class="save btn btn-primary px-4"
                                value="${message(code: 'default.button.update.label', default: 'Update')}"/>
                <g:actionSubmit action="approveMessage" name="approve" class="save btn btn-success"
                                value="${message(code: 'institutionMessage.approve.label', default: 'Approve and Send')}"/>
            </div>
        </g:if>
    </g:form>

<g:if test="${institutionMessageInstance.approved}">
    <div class="card shadow-sm mt-4">
        <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Recipients</h2>
        <div class="card-body">
            <p>
                This message was sent to the following
                <g:if test="${recipientList.size() > 0}"><strong>${recipientList.size()}</strong></g:if>
                recipients:
            </p>
            <table class="table table-hover align-middle border-top">
                <thead class="table-light">
                <tr class="fs-7 text-uppercase text-muted border-bottom">
                    <th style="width: 50%; padding: 5px;">Recipient</th>
                    <th style="width: 30%; padding: 5px;">Date Sent</th>
                    <th style="width: 20%; padding: 5px;">Status</th>
                </tr>
                </thead>
                <tbody class="fs-7">
            <g:each in="${recipientList}" var="recipient" status="idx">
                    <tr>
                        <td style="padding: 5px;">${recipient.recipientUser.displayName} (${recipient.recipientUser.email})</td>
                        <td style="padding: 5px;"><g:formatDate format="yyyy-MM-dd HH:mm"
                                                                date="${institutionMessageInstance.dateSent}"/></td>

                    <g:if test="${recipient.sendStatus != MessageAudit.STATUS_SEND_OK}">
                        <td style="padding: 5px; color: red; font-weight: bold;">
                    </g:if>
                    <g:else>
                        <td style="padding: 5px;">
                    </g:else>
                            ${MessageAudit.getStatusLabel(recipient.sendStatus)}
                        </td>

                    </tr>
            </g:each>
                </tbody>
            </table>
        </div>
    </div>
</g:if>
</div>

<asset:javascript src="institution-message-recipient.js" asset-defer="" />
<asset:script type="text/javascript">
$(document).ready(function () {
<g:if test="${!institutionMessageInstance.approved}">
    InstitutionMessageRecipient.init({
        recipientSelector:      "#recipient",
        recipientContainerSelector: "#recipient-container",
        recipientTypeSelector:  ".recipient-type",
        institutionSelector:    ".institution",
        loadingSelector:        ".loading-recipient",
        initialRecipientType:   "${institutionMessageInstance.getRecipientType()}",
        selectedUserId:         ${(institutionMessageInstance?.getRecipientUser()?.id ?: 0)},
        selectedProjectIds:     "${(institutionMessageInstance?.getRecipientProjectList()) ? institutionMessageInstance.getRecipientProjectList()*.id.join(',') : ''}".split(',').map(function (v) { return v.trim(); }).filter(function (v) { return v && v !== "0"; }),
        includeOptOut: false,
        isApproved: ${institutionMessageInstance.approved ? 'true' : 'false'},
        urls: {
            users: function () {
                return "${createLink(controller: 'institutionAdmin', action: 'getUsersForInstitution', id: institutionMessageInstance?.institution?.id)}";
            },
            projects: function () {
                return "${createLink(controller: 'institutionAdmin', action: 'getActiveProjectsForInstitution', id: institutionMessageInstance?.institution?.id)}";
            }
        }
    });
</g:if>
});
</asset:script>

</body>
</html>
