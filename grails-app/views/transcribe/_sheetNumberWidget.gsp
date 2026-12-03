<div class="sheetNumberWidget row" targetField="${field.fieldType}">

        <div class="col-lg-3">
            <g:textField tabindex="${tabindex}" name="${field.fieldType}.sheetNumber" class="form-control sheetNumber"
                         value="" validationRule="${field.validationRule}"/>
        </div>

        <div class="col-lg-2 text-center mt-2">
            of
        </div>

        <div class="col-lg-3">
            <g:textField tabindex="${tabindex}" name="${field.fieldType}.sheetNumberOf" class="form-control sheetNumberOf"
                         value="" validationRule="${field.validationRule}"/>
        </div>

        <div class="col-lg-3 text-nowrap mt-2">
            (if&nbsp;noted)
        </div>

    <g:hiddenField id="recordValues.0.${field.fieldType}" name="recordValues.0.${field.fieldType}" value="${value}"/>
</div>