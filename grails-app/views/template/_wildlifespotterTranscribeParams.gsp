<%@ page import="au.org.ala.volunteer.AutoValidationType" %>
<div class="mb-3 form-check">
    <g:checkBox class="form-check-input" name="hideDefaultButtons" data-default="true"/>
    <label class="form-check-label fw-semibold" for="hideDefaultButtons">
        <g:message code="template.hideDefaultButtons.label" default="Hide Default Buttons"/>
    </label>
</div>

<div class="mb-3 form-check">
    <g:checkBox class="form-check-input" name="hideSectionNumbers" data-default="true"/>
    <label class="form-check-label fw-semibold" for="hideSectionNumbers">
        <g:message code="template.hideSectionNumbers.label" default="Hide Section Numbers"/>
    </label>
</div>

<div class="mb-3 form-check">
    <g:checkBox class="form-check-input" name="exportGroupByIndex" data-default="true"/>
    <label class="form-check-label fw-semibold" for="exportGroupByIndex">
        <g:message code="template.exportGroupByIndex.label" default="Group fields by index in CSV export"/>
    </label>
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="autoValidationType">
        <g:message code="template.autoValidationType.label" default="System Validation Type"/>&nbsp;&nbsp;
        <cl:helpText>
            <g:message code="template.autoValidationType.helptext"
                       default="Select the field combination that the System will use for comparison when auto-validating."/>
        </cl:helpText>
    </label>
    <g:select class="form-select"
              name="autoValidationType"
              from="${AutoValidationType.values()}"
              optionValue="label"
              value="${AutoValidationType.getDefault()}" />
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="jumpNTasks">
        <g:message code="template.wildlifeSpotter.jump.label" default="Number of tasks to jump on save / skip"/>
    </label>
    <g:field type="number" name="jumpNTasks" min="1" max="10" data-default="6" class="form-control"/>
</div>

<div class="mb-3">
    <g:link class="btn btn-sm btn-outline-secondary" controller="template" action="wildlifeTemplateConfig" id="${templateInstance.id}">Configure Wildlife Spotter Entries</g:link>
</div>
