<%@ page import="au.org.ala.volunteer.InstitutionMessage" %>
<style type="text/css">
.loader {
    border: 4px solid #e0e0e0; /* Light grey */
    border-top: 4px solid #000000;
    border-radius: 50%;
    width: 2.475rem;
    height: 2.475rem;
    animation: spin 1s linear infinite;
}

@keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
}

.float-right {
    position: absolute;
    z-index: 2;
    display: block;
    /*line-height: 2.375rem;*/
    text-align: center;
    pointer-events: none;
    color: #aaa;
    right:40px;
    top: 4px;
}
</style>

<div class="mb-3">
    <label class="form-label fw-semibold" for="institution">
        <g:message code="institution.label" default="Institution"/>
    </label>
    <g:select class="form-select institution" name="institution" from="${institutionList}"
              optionKey="id" optionValue="name"
              disabled="${(disableEdit || institutionMessageInstance?.institution?.id)}"
              value="${institutionMessageInstance?.institution?.id}" />
    <g:if test="${(disableEdit || institutionMessageInstance?.institution?.id)}">
        <input type="hidden" name="institution" value="${institutionMessageInstance?.institution?.id}"/>
    </g:if>
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="recipientType">
        <g:message code="institutionMessage.recipientType.label" default="Recipient Type"/>
    </label>
    <g:select class="form-select recipient-type" optionKey="key" optionValue="value"
              disabled="${(disableEdit)}"
              name="recipientType" from="${recipientTypeList}" value="${recipientType}" />
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="recipient">
        <g:message code="institutionMessage.recipient.label" default="Recipient"/>
    </label>
    <div class="clearfix loading-recipient d-none">
        <div class="loader" role="status">
            <span class="visually-hidden">Loading...</span>
        </div>
    </div>
    <span id="recipient-container" class="d-none">
    <select name="recipient"
            class="form-select"
            data-live-search="true"
            title="Select a recipient"
            id="recipient"></select>
    </span>
</div>

<div class="mb-3 form-group required">
    <label class="form-label fw-semibold" for="subject">
        <g:message code="institutionMessage.subject.label" default="Subject"/>
    </label>
    <g:textField class="form-control"
                 name="subject"
                 disabled="${(disableEdit)}"
                 required="required"
                 value="${institutionMessageInstance?.subject}"/>
</div>

<div class="mb-3 form-check">
    <g:checkBox name="includeContact"
                class="form-check-input"
                id="includeContact"
                disabled="${(disableEdit)}"
                checked="${institutionMessageInstance?.includeContact}" />
    <label for="includeContact" class="form-label fw-semibold">
        <g:message code="institutionMessage.includeContact.label" default="Include Institution Contact" /><br />
        <small id="includeContactHelp" class="form-text text-muted"><g:message code="institutionMessage.includeContact.help" default="Include Contact Details in Message" /></small>
    </label>
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="body">
        <g:message code="institutionMessage.body.label" default="Message Body"/>
    </label>
    <g:if test="${disableEdit}">
        <div style="margin-top: 0.5em; margin-bottom: 2em;">
            <%=institutionMessageInstance?.body%>
        </div>
    </g:if>
    <g:else>
        <g:textArea name="body" rows="10" class="mce form-control" value="${institutionMessageInstance?.body}" />
    </g:else>
</div>

<asset:javascript src="tinymce-simple" asset-defer=""/>