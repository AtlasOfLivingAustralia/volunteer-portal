<%@ page import="au.org.ala.volunteer.Institution" %>
<input type="hidden" name="entry" value="${entry}" />

<g:if test="${cards}">
    <div class="row g-4">
    <div class="col-xl-8 d-flex flex-column">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Institution details</h2>
            <div class="card-body">
</g:if>
<div class="g-2">
    <cl:ifSiteAdmin>
        <g:if test="${mode == 'edit' && institutionInstance?.isApproved}">
            <div class="form-check form-switch mb-3">
                <g:checkBox name="isInactive" class="form-check-input ${hasErrors(bean: institutionInstance, field: 'isInactive', 'is-invalid')}" role="switch" value="${institutionInstance?.isInactive}" />
                <label class="form-check-label fw-semibold" for="isInactive">
                    <g:message code="institution.isInactive.label" default="Inactive"/>
                </label>
                <cl:fieldError bean="${institutionInstance}" field="isInactive"/>
            </div>
        </g:if>
    </cl:ifSiteAdmin>

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="name">
            <g:message code="institution.name.label" default="Name"/>
        </label>
        <g:textField class="form-control ${hasErrors(bean: institutionInstance, field: 'name', 'is-invalid')}" name="name" required="required" value="${institutionInstance?.name}"/>
        <cl:fieldError bean="${institutionInstance}" field="name"/>
    </div>

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="acronym">
            <g:message code="institution.acronym.label" default="Acronym"/>
        </label>
        <g:textField class="form-control ${hasErrors(bean: institutionInstance, field: 'acronym', 'is-invalid')}" name="acronym" required="required" value="${institutionInstance?.acronym}"/>
        <cl:fieldError bean="${institutionInstance}" field="acronym"/>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="shortDescription">
            <g:message code="institution.shortDescription.label" default="Short Description"/>
        </label>
        <g:textArea class="form-control ${hasErrors(bean: institutionInstance, field: 'shortDescription', 'is-invalid')}" name="shortDescription" rows="2" value="${institutionInstance?.shortDescription}"/>
        <cl:fieldError bean="${institutionInstance}" field="shortDescription"/>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="description">
            <g:message code="institution.description.label" default="Description"/>
        </label>
        <g:textArea name="description" rows="10" class="mce form-control ${hasErrors(bean: institutionInstance, field: 'description', 'is-invalid')}" value="${institutionInstance?.description}" />
        <cl:fieldError bean="${institutionInstance}" field="description"/>
    </div>

    <g:if test="${institutionInstance?.collectoryUid}">
        <div class="mb-3">
            <label class="form-label fw-semibold" for="collectoryUid">
                <g:message code="institution.collectoryUid.label" default="Collectory Uid"/>
            </label>
            <g:textField name="collectoryUid" class="form-control ${hasErrors(bean: institutionInstance, field: 'collectoryUid', 'is-invalid')}" value="${institutionInstance?.collectoryUid}"/>
            <cl:fieldError bean="${institutionInstance}" field="collectoryUid"/>
        </div>
    </g:if>
<g:if test="${cards}">
            </div>
            </div>
        </section>
    </div>
    <div class="col-xl-4 d-flex flex-column gap-4">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Contact details</h2>
            <div class="card-body">
</g:if>

    <div class="mb-3 form-group required">
        <g:if test="${!institutionInstance?.isApproved && !institutionInstance.createdBy}">
            <blockquote class="small">
                <i class="bi bi-info-lg me-2" aria-hidden="true"></i>This institution's contact/admin does not have an ALA account. You will be assigned
            Institution Admin when approving this institution.
            </blockquote>
        </g:if>

        <label class="form-label fw-semibold" for="contactName">
            <g:message code="institution.contactName.label" default="Contact Name"/>
        </label>
        <g:textField name="contactName" class="form-control ${hasErrors(bean: institutionInstance, field: 'contactName', 'is-invalid')}" value="${institutionInstance?.contactName}" required="required"/>
        <cl:fieldError bean="${institutionInstance}" field="contactName"/>
    </div>

    <div class="mb-3 form-group required">
        <label class="form-label fw-semibold" for="contactEmail">
            <g:message code="institution.contactEmail.label" default="Contact Email"/>
        </label>
        <g:field type="email" name="contactEmail" class="form-control inst-contact-email ${hasErrors(bean: institutionInstance, field: 'contactEmail', 'is-invalid')}" value="${institutionInstance?.contactEmail}" required="required"/>
        <cl:fieldError bean="${institutionInstance}" field="contactEmail"/>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="contactPhone">
            <g:message code="institution.contactPhone.label" default="Contact Phone"/>
        </label>
        <g:textField name="contactPhone" class="form-control ${hasErrors(bean: institutionInstance, field: 'contactPhone', 'is-invalid')}" value="${institutionInstance?.contactPhone}"/>
        <cl:fieldError bean="${institutionInstance}" field="contactPhone"/>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="websiteUrl">
            <g:message code="institution.websiteUrl.label" default="Website URL"/>
        </label>
        <g:textField name="websiteUrl" class="form-control ${hasErrors(bean: institutionInstance, field: 'websiteUrl', 'is-invalid')}" value="${institutionInstance?.websiteUrl}"/>
        <cl:fieldError bean="${institutionInstance}" field="websiteUrl"/>
    </div>

    <g:if test="${entry == 'CREATE' || (mode == 'edit' && institutionInstance?.isApproved)}">
        <div class="mb-3 form-check">
            <g:checkBox name="displayContact" class="form-check-input ${hasErrors(bean: institutionInstance, field: 'displayContact', 'is-invalid')}" value="${institutionInstance?.displayContact}" />
            <label class="form-check-label fw-semibold" for="displayContact">
                <g:message code="institution.displayContact.label" default="Display Contact Details"/>
            </label>
            <cl:fieldError bean="${institutionInstance}" field="displayContact"/>
        </div>
    </g:if>

<g:if test="${cards}">
            </div>
        </section>
</g:if>

<g:if test="${entry == 'CREATE' || (mode == 'edit' && institutionInstance?.isApproved)}">
    <g:if test="${cards}">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Theme settings</h2>
            <div class="card-body">
    </g:if>
    <div class="mb-3">
        <label class="form-label fw-semibold" for="imageCaption">
                <g:message code="institution.imageCaption.label" default="Image caption/attribution"/>
        </label>
        <g:textField name="imageCaption" class="form-control ${hasErrors(bean: institutionInstance, field: 'imageCaption', 'is-invalid')}" value="${institutionInstance?.imageCaption}"/>
        <cl:fieldError bean="${institutionInstance}" field="imageCaption"/>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="themeColour">
            <g:message code="institution.themeColour.label" default="Theme colour code (hex)"/>
        </label>
        <div class="input-group colpick" data-format="hex">
            <g:textField name="themeColour" class="form-control ${hasErrors(bean: institutionInstance, field: 'themeColour', 'is-invalid')}" value="${institutionInstance?.themeColour}"/>
            <span class="input-group-text"><i></i></span>
            <cl:fieldError bean="${institutionInstance}" field="themeColour"/>
        </div>
    </div>
    <g:if test="${cards}">
            </div>
        </section>
    </g:if>
</g:if>

<g:if test="${cards}">
    </div>
    </div>
</g:if>
<g:else>
    </div>
</g:else>

<asset:javascript src="bootstrap-colorpicker" asset-defer="" />
<asset:javascript src="tinymce-simple" asset-defer=""/>
<asset:script>
    jQuery(function ($) {
        $('.colpick').colorpicker({ component: '.input-group-text' });
    });
</asset:script>