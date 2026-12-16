<%@ page import="groovy.json.StringEscapeUtils" %>
<g:set var="helpIconUrl" value="${resource(dir: 'images', file: 'info-square.svg')}"/>
<g:if test="${!entriesField}">
    <div class="alert alert-danger">
        No entriesField defined. Each template will require a specific field defined to capture the number of entries. Please consult with the <g:message
                code="default.application.name"/> team for more details.
    </div>
</g:if>

<g:hiddenField name="recordValues.0.${entriesField?.fieldType}" id="recordValues.0.${entriesField?.fieldType}"
               value="${recordValues?.get(0)?.get(entriesField?.fieldType?.name()) ?: entriesField?.defaultValue ?: 0}"/>
<g:set var="numItems"
       value="${(recordValues?.get(0)?.get(entriesField?.fieldType?.name()) ?: entriesField?.defaultValue ?: "0").toInteger()}"/>
<g:set var="picklistServiceBean" value="${grailsApplication?.mainContext?.getBean('picklistService')}"/>
<g:if test="${fieldList}">
    <div id="observationFields" entriesFieldId="recordValues.0.${entriesField?.fieldType}">
    </div>
    <button type="button" class="btn btn-sm btn-primary mt-2" id="btnAddRow">
        <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add&nbsp;Row</button>
</g:if>

<asset:script>
    let entries = [
    <g:each in="${0..numItems}" var="i">
        [
        <g:each in="${fieldList}" var="field" status="fieldIndex">
            <g:set var="fieldLabel" value="${field.label ?: field.fieldType.label}"/>
            <g:set var="fieldName" value="${field.fieldType.name()}"/>
            <g:set var="fieldValue" value="${recordValues?.get(i)?.get(field.fieldType.name())?.encodeAsHTML()?.replaceAll('\\\'', '&#39;')?.replaceAll('\\\\', '\\\\\\\\')}"/>
            <g:set var="helpMarkup"><g:if test="${field.helpText}"><cl:helpText placement="${fieldIndex == 0 ? 'left' : 'auto'}">${field.helpText}</cl:helpText></g:if></g:set>
            <g:set var="picklistOptions"
                   value="${(field.type?.toString() in ['select', 'radio'] && taskInstance?.project) ? (picklistServiceBean?.getPicklistItemsForProject(field.fieldType, taskInstance.project, field.fieldTypeClassifier)?.collect { it.value } ?: []) : []}"/>
            {
                "name": "${fieldName.encodeAsJavaScript()}",
                "label": "${fieldLabel.encodeAsJavaScript()}",
                "fieldType": "${field.type?.toString()?.encodeAsJavaScript()}",
                "helpHtml": "${helpMarkup.toString().trim().encodeAsJavaScript()}",
                "options": [<g:each in="${picklistOptions}" var="option" status="optionIndex">"${option?.encodeAsJavaScript()}"<g:if test="${optionIndex < picklistOptions.size() - 1}">,</g:if></g:each>],
                "value": "${fieldValue.encodeAsJavaScript()}"
            }<g:if test="${fieldIndex < fieldList.size() - 1}">,</g:if>
        </g:each>
        ]<g:if test="${i < numItems}">,</g:if>
    </g:each>
    ];

    function toDecimalDegrees(deg, min, sec, dir) {
        let total = deg + (min / 60.0) + (sec / 3600.0);
        if (dir === 'W' || dir === 'S') { total *= -1 }
        return total;
    }

    function decimalToDegrees(dec) {
        if (dec == null || dec === '') return dec;
        return Math.floor(Math.abs(dec));
    }

    function decimalToMinutes(dec) {
        if (dec == null || dec === '') return dec;
        return Math.floor((Math.abs(dec) * 60) % 60);
    }

    function decimalToSeconds(dec) {
        if (dec == null || dec === '') return dec;
        return bvp.round((Math.abs(dec) * 3600) % 60, 5);
    }

    function escapeHtml(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function sanitizeToken(value) {
        return String(value == null ? '' : value).replace(/[^a-zA-Z0-9_-]/g, '-');
    }

    function controlId(name, entryIndex, fieldIndex, optionIndex) {
        let id = name + '-' + entryIndex + '-' + fieldIndex;
        if (optionIndex != null) {
            id += '-' + optionIndex;
        }
        return id;
    }

    function getFieldColumnClass(fieldType) {
        switch (fieldType) {
            case 'textarea':
                return 'col-12 col-lg-6';
            case 'radio':
                return 'col-12 col-md-6 col-lg-4';
            case 'latLong':
                return 'col-12 col-md-6 col-lg-4';
            case 'text':
            case 'number':
            case 'date':
            case 'select':
            default:
                return 'col-12 col-sm-6 col-md-4 col-lg-3';
        }
    }

    function renderHelpButton(helpHtml, suffix) {
        if (!helpHtml) {
            return '';
        }
        const doc = new DOMParser().parseFromString(helpHtml, 'text/html');
        const trigger = doc.querySelector('.fieldHelp');
        if (!trigger) {
            return '';
        }
        const title = trigger.getAttribute('title') || '';
        const placement = trigger.getAttribute('placement') || 'auto';
        const customClass = trigger.getAttribute('customClass') || '';
        return '<button type="button" id="help-' + suffix + '" class="fieldHelp btn btn-link btn-sm p-0 align-baseline text-secondary ms-1" data-bs-toggle="tooltip" title="' + escapeHtml(title) + '"' +
            ' placement="' + escapeHtml(placement) + '"' +
            (customClass ? ' customClass="' + escapeHtml(customClass) + '"' : '') +
            ' aria-label="Field help for this field"><span class="help-container"><img src="${helpIconUrl}" class="field-help-icon" alt="" aria-hidden="true"></span></button>';
    }

    function shouldUseInlineRadio(options) {
        if (!options || options.length === 0 || options.length > 3) {
            return false;
        }
        return options.every(function(option) {
            return String(option || '').length <= 20;
        });
    }

    function renderTextLikeInput(e, name, inputId, type) {
        return '<input type="' + type + '" name="' + name + '" value="' + escapeHtml(e.value) + '" id="' + inputId + '" class="' + escapeHtml(e.name) + ' form-control form-control-sm"/>';
    }

    function renderRadioField(e, name, entryIndex, fieldIndex) {
        const options = e.options || [];
        const inline = shouldUseInlineRadio(options);
        let html = inline ? '<div class="d-flex flex-wrap gap-3 pt-1">' : '<div class="pt-1">';
        for (let optionIndex = 0; optionIndex < options.length; optionIndex++) {
            const option = options[optionIndex];
            const optionId = controlId(name, entryIndex, fieldIndex, optionIndex);
            const escapedOption = escapeHtml(option);
            html += '<div class="form-check' + (inline ? ' form-check-inline mb-0' : '') + '">';
            html += '<input class="form-check-input" type="radio" name="' + name + '" id="' + optionId + '" value="' + escapedOption + '"';
            if (String(e.value) === String(option)) {
                html += ' checked';
            }
            html += '>';
            html += '<label class="form-check-label fw-semibold" for="' + optionId + '">' + escapedOption + '</label>';
            html += '</div>';
        }
        html += '</div>';
        return html;
    }

    function renderFieldControl(e, name, entryIndex, fieldIndex) {
        const inputId = controlId(name, entryIndex, fieldIndex);
        if (e.fieldType === 'textarea') {
            return '<textarea name="' + name + '" rows="3" id="' + inputId + '" class="' + escapeHtml(e.name) + ' form-control form-control-sm">' + escapeHtml(e.value) + '</textarea>';
        }
        if (e.fieldType === 'select') {
            let html = '<select name="' + name + '" id="' + inputId + '" class="' + escapeHtml(e.name) + ' form-select form-select-sm">';
            html += '<option value=""></option>';
            const options = e.options || [];
            for (let optionIndex = 0; optionIndex < options.length; optionIndex++) {
                const option = options[optionIndex];
                const escapedOption = escapeHtml(option);
                html += '<option value="' + escapedOption + '"';
                if (String(e.value) === String(option)) {
                    html += ' selected';
                }
                html += '>' + escapedOption + '</option>';
            }
            html += '</select>';
            return html;
        }
        if (e.fieldType === 'radio') {
            return renderRadioField(e, name, entryIndex, fieldIndex);
        }
        if (e.fieldType === 'latLong') {
            const latLongId = name;
            let html = '<div class="row g-2">';
            html += '<div class="col-3"><input type="text" id="' + latLongId + '-degrees" name="' + name + '.degrees" placeholder="D" class="' + escapeHtml(e.name) + ' degrees form-control form-control-sm latlon" value="' + escapeHtml(decimalToDegrees(e.value)) + '" data-field="' + name + '" /></div>';
            html += '<div class="col-3"><input type="text" id="' + latLongId + '-minutes" name="' + name + '.minutes" placeholder="M" class="' + escapeHtml(e.name) + ' minutes form-control form-control-sm latlon" value="' + escapeHtml(decimalToMinutes(e.value)) + '" data-field="' + name + '" /></div>';
            html += '<div class="col-3"><input type="text" id="' + latLongId + '-seconds" name="' + name + '.seconds" placeholder="S" class="' + escapeHtml(e.name) + ' seconds form-control form-control-sm latlon" value="' + escapeHtml(decimalToSeconds(e.value)) + '" data-field="' + name + '" /></div>';

            let directionFrom;
            let direction;
            if ((e.name).match(/lat/i)) {
                direction = e.value < 0 ? 'S' : 'N';
                directionFrom = ['N', 'S'];
            } else {
                direction = e.value < 0 ? 'W' : 'E';
                directionFrom = ['E', 'W'];
            }
            html += '<div class="col-3"><select class="form-select form-select-sm direction latlon" id="' + latLongId + '-direction" name="' + name + '.direction" data-field="' + name + '">';
            for (let directionIndex = 0; directionIndex < directionFrom.length; directionIndex++) {
                html += '<option value="' + directionFrom[directionIndex] + '" ';
                if (direction === directionFrom[directionIndex]) {
                    html += 'selected';
                }
                html += '>' + directionFrom[directionIndex] + '</option>';
            }
            html += '</select></div>';
            html += '</div><input type="hidden" name="' + name + '" value="' + escapeHtml(e.value) + '" id="' + latLongId + '" />';
            return html;
        }

        return renderTextLikeInput(e, name, inputId, 'text');
    }

    function renderEntries() {
        try {
            let htmlStr = "";
            let itemCount = 0;
            for (let entryIndex in entries) {
                htmlStr += '<div class="card mb-3 shadow-sm">';
                htmlStr += '<div class="card-header py-2 px-3 d-flex justify-content-between align-items-center">';
                htmlStr += '<span class="fw-semibold small">Record #' + (parseInt(entryIndex) + 1) + '</span>';
                if (entries.length > 1) {
                    htmlStr += '<button type="button" class="btn btn-sm btn-outline-danger" data-delete-entry="' + entryIndex + '"><span class="bi bi-x-lg" aria-hidden="true"></span> Remove</button>';
                }
                htmlStr += '</div>';
                htmlStr += '<div class="card-body p-3"><div class="row g-3 align-items-start">';
                for (let fieldIndex in entries[entryIndex]) {
                    let e = entries[entryIndex][fieldIndex];
                    let name = "recordValues." + entryIndex + "." + e.name;
                    const inputId = controlId(name, entryIndex, fieldIndex);
                    const helpButton = renderHelpButton(e.helpHtml, sanitizeToken(inputId));
                    const hasRadioOptions = e.fieldType === 'radio' && e.options && e.options.length > 0;
                    const labelForId = hasRadioOptions ? controlId(name, entryIndex, fieldIndex, 0) : inputId;
                    htmlStr += '<div class="' + getFieldColumnClass(e.fieldType) + '">';
                    htmlStr += '<label for="' + labelForId + '" class="form-label mb-1 small fw-semibold">' + escapeHtml(e.label) + helpButton + '</label>';
                    htmlStr += renderFieldControl(e, name, entryIndex, fieldIndex);
                    htmlStr += '</div>';
                }
                htmlStr += '</div></div></div>';
                itemCount++;
            }
            $("#observationFields").html(htmlStr);
            $("#recordValues\\.0\\.${entriesField?.fieldType}").attr('value', itemCount - 1);
            bvp.bindTooltips("#observationFields .fieldHelp");
        } catch (e) {
            alert(e)
        }
    }

    function syncEntries() {
        for (let entryIndex in entries) {
            for (let fieldIndex in entries[entryIndex]) {
                let e = entries[entryIndex][fieldIndex];
                let fieldId = bvp.escapeIdPart(controlId('recordValues.' + entryIndex + '.' + e.name, entryIndex, fieldIndex));
                if (e.fieldType === 'radio') {
                    e.value = $('input[name="recordValues.' + entryIndex + '.' + e.name + '"]:checked').val() || '';
                } else if (e.fieldType === 'latLong') {
                    e.value = $('#recordValues\\.' + entryIndex + '\\.' + e.name).val();
                } else {
                    e.value = $('#' + fieldId).val();
                }
            }
        }
    }

    function addEntry() {
        try {
            // first we need to save any edits to the entry list
            syncEntries();
            let entry = [
    <g:each in="${fieldList}" var="field" status="fieldIndex">
        <g:set var="fieldLabel" value="${field.label ?: field.fieldType.label}"/>
        <g:set var="fieldName" value="${field.fieldType.name()}"/>
        <g:set var="helpMarkup"><g:if test="${field.helpText}"><cl:helpText placement="${fieldIndex == 0 ? 'left' : 'auto'}">${field.helpText}</cl:helpText></g:if></g:set>
        <g:set var="picklistOptions"
               value="${(field.type?.toString() in ['select', 'radio'] && taskInstance?.project) ? (picklistServiceBean?.getPicklistItemsForProject(field.fieldType, taskInstance.project, field.fieldTypeClassifier)?.collect { it.value } ?: []) : []}"/>
                {
                    "name": "${fieldName.encodeAsJavaScript()}",
                    "label": "${fieldLabel.encodeAsJavaScript()}",
                    "fieldType": "${field.type?.toString()?.encodeAsJavaScript()}",
                    "helpHtml": "${helpMarkup.toString().trim().encodeAsJavaScript()}",
                    "options": [<g:each in="${picklistOptions}" var="option" status="optionIndex">"${option?.encodeAsJavaScript()}"<g:if test="${optionIndex < picklistOptions.size() - 1}">,</g:if></g:each>],
                    "value": ""
                }<g:if test="${fieldIndex < fieldList.size() - 1}">,</g:if>
    </g:each>
            ];
            entries.push(entry);
            renderEntries();
        } catch (e) {
            alert(e)
        }
    }

    function deleteEntry(index) {
        syncEntries();
        if (entries.length > 1 && index >= 0 && index < entries.length) {
            entries.splice(index, 1);
            renderEntries();
        }
        return false;
    }

    $(document).ready(function() {
    // prevent enter key submitting form
        $(window).keydown(function(event) {
            if (event.keyCode === 13 && event.target.nodeName !== "TEXTAREA") {
                event.preventDefault();
                return false;
            }
        });

        $('#observationFields').on('change', '.latlon', function(e) {
            let $this = $(e.target);
            let field = bvp.escapeIdPart($this.data('field'));
            let $field = $('#' + field);
            let deg = parseFloat($('#'+field+'-degrees').val()) || 0;
            let min = parseFloat($('#'+field+'-minutes').val()) || 0;
            let sec = parseFloat($('#'+field+'-seconds').val()) || 0;
            let dir = $('#'+field+'-direction').val();
            $field.val(toDecimalDegrees(deg, min, sec, dir));
        });

        $("#btnAddRow").click(function(e) {
            e.preventDefault();
            addEntry();
        });

        $('#observationFields').on('click', '[data-delete-entry]', function(e) {
            e.preventDefault();
            deleteEntry(parseInt($(this).attr('data-delete-entry'), 10));
        });

        renderEntries();
    });

</asset:script>