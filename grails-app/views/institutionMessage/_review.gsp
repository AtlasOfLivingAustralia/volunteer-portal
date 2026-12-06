<%@ page import="au.org.ala.volunteer.DateConstants; au.org.ala.volunteer.InstitutionMessage" %>

<style>
    .message a {
        text-decoration: underline;
    }
</style>



    <!-- Main Card -->
    <div class="card shadow-sm">
        <!-- Metadata Grid -->
        <div class="card-header bg-white py-3">
            <div class="row g-3 small">
                <div class="col-md-6">
                    <div class="text-uppercase text-muted fw-semibold" style="font-size: 0.75rem;"><g:message code="institution.label" default="Institution"/></div>
                    <div class="fs-6 text-dark">${institutionMessageInstance?.institution?.name}</div>
                </div>
                <div class="col-md-6">
                    <div class="text-uppercase text-muted fw-semibold" style="font-size: 0.75rem;"><g:message code="institutionMessage.recipient.label" default="Recipient"/></div>
                    <div class="fs-6 text-dark">
                        <g:if test="${institutionMessageInstance.getRecipientType() == InstitutionMessage.RECIPIENT_TYPE_USER}">
                            <i class="bi bi-person-fill"  title="Recipient Type: User"></i> <span class="message-recipient">${institutionMessageInstance.getRecipientUser()?.displayName}</span>
                        </g:if>
                        <g:elseif test="${institutionMessageInstance.getRecipientType() == InstitutionMessage.RECIPIENT_TYPE_PROJECT}">
                            <g:if test="${institutionMessageInstance.getRecipientProjectList().size() > 1}">
                                <div class="dropdown">
                                    <i class="bi bi-folder-fill" title="Recipient Type: Expedition"></i>
                                    <web:badge element="button" class="bg-light text-dark border dropdown-toggle text-decoration-none"
                                               id="messageRecipientDropdownMenuLink${institutionMessageInstance.id}"
                                               data-bs-toggle="dropdown"
                                               type="button"
                                               aria-expanded="false">
                                        ${institutionMessageInstance.getRecipientProjectList().size()} Expeditions
                                    </web:badge>
                                    <ul class="dropdown-menu" aria-labelledby="messageRecipientDropdownMenuLink${institutionMessageInstance.id}">
                                        <g:each in="${institutionMessageInstance.getRecipientProjectList()}" var="project">
                                            <li><span class="dropdown-item">${project.name}</span></li>
                                        </g:each>
                                    </ul>
                                </div>
                            </g:if>
                            <g:else>
                                <g:set var="project" value="${institutionMessageInstance.getRecipientProjectList()?.first()}"/>
                                <span class="message-recipient">${project?.name}</span>
                            </g:else>
                        </g:elseif>
                        <g:else>
                            <i class="bi bi-building-fill" title="Recipient Type: Institution"></i> Institution
                        </g:else>
                    </div>
                </div>
                <div class="col-sm-4">
                    <div class="text-uppercase text-muted fw-semibold" style="font-size: 0.75rem;">
                        <g:message code="institutionMessage.createdBy.label" default="Created By"/>
                    </div>
                    <div class="text-dark">${institutionMessageInstance?.createdBy?.displayName}</div>
                </div>
                <div class="col-sm-4">
                    <div class="text-uppercase text-muted fw-semibold" style="font-size: 0.75rem;">Date Created</div>
                    <div class="text-dark">${formatDate(date: institutionMessageInstance.dateCreated, format: DateConstants.DATE_TIME_FORMAT)}</div>
                </div>
                <div class="col-sm-4">
                    <div class="text-uppercase text-muted fw-semibold" style="font-size: 0.75rem;">Date Sent</div>
                    <div class="text-dark">${formatDate(date: institutionMessageInstance.dateSent, format: DateConstants.DATE_TIME_FORMAT)}</div>
                </div>
                <div class="col-12">
                    <div class="text-uppercase text-muted fw-semibold" style="font-size: 0.75rem;">
                        <g:message code="institutionMessage.includeContact.label" default="Include Institution Contact" />
                    </div>
                    <div>
                        <span class="badge bg-secondary-subtle text-secondary">
                            ${(institutionMessageInstance?.includeContact) ? "Yes" : "No"}
                        </span>
                    </div>
                    <div class="mt-2">
                        <ul class="list-group list-group-flush">
                            <g:if test="${institutionMessageInstance?.includeContact}">
                                <li class="list-group-item">${institutionMessageInstance.institution.contactName} (${institutionMessageInstance.institution.contactEmail})</li>
                            </g:if>
                        </ul>
                    </div>
                </div>
            </div>
        </div>

        <!-- Message Content -->
        <div class="card-body p-4">
            <div class="mb-3">
                <span class="text-uppercase text-muted fw-semibold d-block mb-1" style="font-size: 0.75rem;">
                    <g:message code="institutionMessage.subject.label" default="Subject"/>
                </span>
                <h2 class="h5 mb-0">${institutionMessageInstance?.subject}</h2>
            </div>

            <div class="p-3 p-md-4 bg-body-tertiary border rounded-2 text-body" style="white-space: pre-line;">
                <%=institutionMessageInstance?.body%>
            </div>
        </div>
    </div>

