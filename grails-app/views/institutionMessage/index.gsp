<%@ page import="java.text.SimpleDateFormat; au.org.ala.volunteer.InstitutionMessage" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'institutionMessage.default.label', default: 'Message')}"/>
    <title><cl:pageTitle title="${g.message(code:"institutionMessage.list.label", default:"Institution Messages")}" /></title>
    <style>
        table {
            font-size: 0.9em;
        }
    </style>
</head>

<body class="admin">
    <cl:headerContent title="${message(code: 'institutionMessage.list.label', default: 'Institution Messages')}" selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
            ]
        %>

        <cl:ifSiteAdmin>
            <div class="dropdown">
                <a class="btn btn-secondary dropdown-toggle" id="institutionMessageDropdownMenuButton" data-bs-toggle="dropdown" href="#">
                    <i class="bi bi-gear-fill" aria-hidden="true"></i> Tools
                </a>
                <ul class="dropdown-menu" aria-labelledby="institutionMessageDropdownMenuButton">
                    <li>
                        <a href="${createLink(action: "create", params: params)}" class="dropdown-item"><i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Create ${entityName}</a>
                    </li>
                    <li class="dropdown-divider"></li>
                    <li>
                        <a href="${createLink(action: "approve")}" class="dropdown-item"><i class="bi bi-inbox-fill" aria-hidden="true"></i>&nbsp;Approve ${entityName}</a>
                    </li>
                </ul>
            </div>
        </cl:ifSiteAdmin>
        <cl:ifNotSiteAdmin>
            <a class="btn btn-primary" href="${createLink(action: "create", params: params)}">
                <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Create ${entityName}
            </a>
        </cl:ifNotSiteAdmin>
    </cl:headerContent>

    <div class="container" role="main">
        <div class="card">
            <div class="card-body">
                <p>
                    Welcome to the DigiVol Institution messaging system. This system allows institutions to contact individual
                    volunteers directly, via email, through DigiVol. Institutions can contact individuals, or a group of individuals
                    based on contribution to an expedition or multiple expeditions, or all people who have contributed to an institution's
                    activities.
                </p>
                <p>
                    This tool is intended to allow institutions to contact volunteers with expedition/project updates,
                    results or outcomes. You could also use this system to contact individual volunteers with feedback
                    or information relating to validation.<br>
                    <strong>All</strong> messages will be <u>approved by the DigiVol Admin prior to being sent</u>, this is to
                    ensure that volunteers are sent communications at appropriate times and don’t become overwhelmed with
                    message fatigue. <br>
                    If you have any questions, or think your communication is better sent via the regular DigiVol monthly
                    newsletter, then please contact <a href="mailto:digivol@australian.museum">digivol@australian.museum</a>.
                </p>
                <p>
                    Please note, volunteers can opt-out of receiving messages from this tool and will be noted as such when composing new messages.
                </p>
            </div>
        </div>
        <div class="card">
            <div class="card-body">
                <div class="row">
                    <div class="col-12">
                        <g:select class="form-select institutitonFilter" name="institution" from="${institutionList}"
                                  optionKey="id"
                                  value="${params?.institution}" noSelection="['':'- Filter by Institution -']" />
                    </div>
                </div>
                <div class="row mb-2">
                    <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                        <web:badge badge="default" class="me-1">${formatNumber(number: messageCount ?: 0, format: '###,###')} Messages found</web:badge>
                    </div>
                </div>
                <div class="row">
                    <div class="col-md-12 table-responsive">
                        <table class="table table-hover align-middle border-top">
                            <thead class="table-light">
                            <tr class="fs-7 text-uppercase text-muted border-bottom">
                                <g:sortableColumn property="date_created"
                                                  title="${message(code: 'institutionMessage.dateCreated.label', default: 'Date Created')}"
                                                  params="${params}"/>

                                <g:sortableColumn property="subject"
                                                  title="${message(code: 'institutionMessage.subject.label', default: 'Subject')}"
                                                  params="${params}"/>

                                <g:sortableColumn property="sender"
                                                  title="${message(code: 'institutionMessage.sender.label', default: 'Sender')}"
                                                  params="${params}"/>

                                <th>Recipient</th>

                                <g:sortableColumn property="status"
                                                  title="${message(code: 'institutionMessage.status.label', default: 'Status')}"
                                                  params="${params}"/>

                                <th><span class="visually-hidden">Actions</span></th>
                            </tr>
                            </thead>
                            <tbody class="fs-7">
                            <g:each in="${messageList}" status="i" var="iMessage">
                                <tr class="${(i % 2) == 0 ? 'even' : 'odd'}"
                                    messageId="${iMessage.id}"
                                    recipientType="${iMessage.getRecipientType()}">
                                    <td style="text-wrap: none; vertical-align: middle;">
                                        <g:formatDate format="yyyy-MM-dd HH:mm"
                                                      date="${iMessage.dateCreated}"/>
                                    </td>
                                    <td class="message-subject"
                                        style="vertical-align: middle; text-wrap: none; width: 30%">
                                        <g:if test="${!iMessage.approved}">
                                            <a title="Edit<cl:ifSiteAdmin>/Approve</cl:ifSiteAdmin> Message"
                                               href="${createLink(controller: 'institutionMessage', action: 'edit', id: iMessage.id)}">${iMessage.subject}</a>
                                        </g:if>
                                        <g:else>
                                            <a title="View Message Details"
                                               href="${createLink(controller: 'institutionMessage', action: 'edit', id: iMessage.id)}">${iMessage.subject}</a>
                                        </g:else>
                                    </td>
                                    <td style="vertical-align: middle; text-wrap: none">${iMessage.createdBy.displayName.capitalize()}</td>
                                    <td style="vertical-align: middle;">
                                    <g:if test="${iMessage.getRecipientType() == InstitutionMessage.RECIPIENT_TYPE_USER}">
                                        <i class="bi bi-person-fill"  title="Recipient Type: User"></i> <span class="message-recipient">${iMessage.getRecipientUser()?.displayName}</span>
                                    </g:if>
                                    <g:elseif test="${iMessage.getRecipientType() == InstitutionMessage.RECIPIENT_TYPE_PROJECT}">
                                        <g:if test="${iMessage.getRecipientProjectList().size() > 1}">
                                            <div class="dropdown">
                                                <i class="bi bi-folder-fill" title="Recipient Type: Expedition"></i>
                                                <web:badge element="button" class="bg-light text-dark border dropdown-toggle text-decoration-none"
                                                           id="messageRecipientDropdownMenuLink${iMessage.id}"
                                                           data-bs-toggle="dropdown"
                                                           type="button"
                                                           aria-expanded="false">
                                                    ${iMessage.getRecipientProjectList().size()} Expeditions
                                                </web:badge>
                                                <ul class="dropdown-menu" aria-labelledby="messageRecipientDropdownMenuLink${iMessage.id}">
                                                    <g:each in="${iMessage.getRecipientProjectList()}" var="project">
                                                        <li><span class="dropdown-item">${project.name}</span></li>
                                                    </g:each>
                                                </ul>
                                            </div>
                                        </g:if>
                                        <g:else>
                                            <i class="bi bi-folder-fill" title="Recipient Type: Expedition"></i>
                                            <g:set var="project" value="${iMessage.getRecipientProjectList()?.first()}"/>
                                            <span class="message-recipient">${project?.name}</span>
                                        </g:else>
                                    </g:elseif>
                                    <g:else>
                                        <i class="bi bi-building-fill" title="Recipient Type: Institution"></i> Institution
                                    </g:else>
                                    </td>
                                    <td style="text-wrap: none; text-align: center">
                                    <g:if test="${iMessage.approved}">
                                        <web:badge badge="success">
                                            <i class="bi bi-check-lg"
                                               title="Approved/Sent: ${new SimpleDateFormat("yyyy-MM-dd HH:mm:ss z").format(iMessage.dateSent)} (by ${iMessage.approvedBy.displayName})"></i>
                                            Sent
                                        </web:badge>
                                    </g:if>
                                    <g:else>
                                        <web:badge badge="warning">
                                            <i class="bi bi-clock" title="Pending approval"></i>
                                            Pending
                                        </web:badge>
                                    </g:else>
                                    </td>
                                    <td class="text-end text-nowrap">
                                        <div class="btn-group btn-group-sm" role="group" aria-label="Message Actions">
                                            <a class="btn btn-sm btn-light border" title="Resend Message"
                                               href="${createLink(controller: 'institutionMessage', action: 'resend', id: iMessage.id)}" aria-label="Resend Message"><i class="bi bi-send-fill" aria-hidden="true"></i></a>

                                    <cl:ifSiteAdmin>
                                        <g:if test="${!iMessage.approved}">
                                            <a class="btn btn-sm btn-danger delete-message" title="Delete Message" aria-label="Delete Message"><i class="bi bi-x-lg" aria-hidden="true"></i></a>
                                        </g:if>
                                    </cl:ifSiteAdmin>
                                        </div>
                                    </td>
                                </tr>
                            </g:each>
                            </tbody>
                        </table>

                        <cl:paginate total="${messageCount ?: 0}" action="index" params="${params}"/>
                    </div>
                </div>
            </div>
        </div>
    </div>

<asset:script type="text/javascript">
    jQuery(function($) {

        $('.institutitonFilter').change(function() {
            let filter = $(this).val();
            var url = "${createLink(controller: 'institutionMessage', action: 'index')}" +
                "?institution=" + filter;
            window.location = url;
        });
<cl:ifSiteAdmin>
        $(".delete-message").click(function(e) {
            e.preventDefault();
            const messageId = $(this).parents("[messageId]").attr("messageId");
            const recipientType = $(this).parents("[recipientType]").attr("recipientType");
            const recipientElem = $(this).closest('tr').find('.message-recipient');
            let recipient = "";
            const subject = $(this).closest('tr').find('.message-subject').html().trim();
            if (recipientType === '${InstitutionMessage.RECIPIENT_TYPE_INSTITUTION}') {
                recipient = "this institution";
            } else {
                if (recipientElem.attr('title') !== undefined && recipientElem.attr('title') !== false) {
                    // Mulitple projects
                    recipient = recipientElem.attr('title');
                } else {
                    recipient = recipientElem.html();
                }
            }

            if (messageId) {
                let confirmMsg = 'Are you sure you wish to delete the message "' + subject + '"';
                if (recipient !== undefined) {
                   confirmMsg += " to " + recipient;
                }
                confirmMsg += "?";

                bvp.confirm(confirmMsg, function() {
                    window.location = "${createLink(controller: 'institutionMessage', action: 'delete')}/" + messageId;
                });
            } else {
                console.log("Missing info: mId: [" + messageId + "], recipientType: [" + recipientType +
                    "], recipient: [" + recipient + "]");
            }
        });
</cl:ifSiteAdmin>
    });
</asset:script>

</body>
</html>