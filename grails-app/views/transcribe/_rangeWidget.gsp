<%@ page import="au.org.ala.volunteer.DarwinCoreField" %>
<%
    def values = ["", "Metres", "Feet"]
    def picklistService = grailsApplication.mainContext.getBean('picklistService')
    def items = picklistService.getPicklistItemsForProject(DarwinCoreField.measurementUnit, taskInstance.project, field.fieldTypeClassifier)
    if (items) {
        values = [""] + items*.value
    }
%>
<div class="row unitRangeWidget form-group ${cssClass}" targetField="${field.fieldType}">
    <div class="col-md-3">
        <g:textField tabindex="${tabindex}" name="${field.fieldType}.minValue" class="form-control rangeMinValue" value=""
                     placeholder="From"/>
    </div>
    <span class="col-md-1 text-muted text-center mt-2">-</span>
    <div class="col-md-3">
        <g:textField tabindex="${tabindex}" name="${field.fieldType}.maxValue" class="form-control rangeMaxValue" value=""
                     placeholder="To"/>
    </div>

    <div class="col-md-5"><g:select tabindex="${tabindex}" class="form-select rangeUnits" name="${field.fieldType}.units" value="" from="${values}"/></div><g:hiddenField id="recordValues.0.${field.fieldType}" name="recordValues.0.${field.fieldType}" value="${value}" validationRule="${field.validationRule}"/></div>