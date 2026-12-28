<%@ page import="au.org.ala.volunteer.FieldDefinitionType; au.org.ala.volunteer.Project" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="templates">
    <title><cl:pageTitle title="${message(code: 'default.manageTemplateFields.label', default: 'Manage Template Fields')}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.manageTemplateFields.label', default: 'Manage Template Fields')} - ${templateInstance.name}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: 'Manage Templates')],
                [link: createLink(controller: 'template', action: 'edit', id: templateInstance.id), label: message(code: 'default.edit.label', args: ['Template'])]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.manageTemplateFields.label', default: 'Manage Template Fields')} - ${templateInstance.name}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-primary" id="btnAddField">
                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>Add field
            </button>
            <button type="button" class="btn btn-outline-secondary" id="btnPreviewTemplate"><i class="bi bi-tv me-1" aria-hidden="true"></i> Preview Template</button>
            <button type="button" class="btn btn-outline-secondary" id="btnExportAsCSV"><i class="bi bi-download me-1" aria-hidden="true"></i> Export as CSV</button>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <g:uploadForm action="importFieldsFromCSV" controller="template" name="fieldImportForm">
                <label for="uploadFile" class="form-label fw-semibold"><g:message code="template.edit.import.fields.label" default="Import Fields from CSV"/></label>
                <div class="row g-2 align-items-center">
                    <g:hiddenField name="id" value="${templateInstance.id}"/>
                    <div class="col-lg-11">
                        <div class="input-group">
                            <input type="file" class="form-control" id="uploadFile" name="uploadFile" accept=".csv,text/csv,text/plain" aria-label="CSV file"/>
                            <button type="button" class="btn btn-secondary" id="btnImportFromCSV">Import from CSV</button>
                        </div>
                    </div>
                    <div class="col-lg-1 d-grid">
                        <button type="button" class="btn btn-outline-secondary" id="btnCleanUpOrdering" title="Clean up ordering" aria-label="Clean up ordering">
                            <i class="bi bi-text-indent-left" aria-hidden="true"></i><span class="d-lg-none"> Clean up ordering</span>
                        </button>
                    </div>
                </div>
            </g:uploadForm>
        </div>
        <div class="card-body">
            <g:render template="/common/notificationAlert"
                      model="[style: 'danger', initiallyVisible: false,
                              alertTitle: message(code: 'default.success.label', default: 'Success'),
                              alertDescription: 'Status message']"/>

            <div class="small text-muted mb-2" id="fieldOrderingStatus" role="status" aria-live="polite"></div>
            <p class="text-muted small mt-3" id="fieldOrderingHelp">Drag a field's handle to reorder. Changes are saved automatically. You can also use the arrows or Move Field button.</p>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top template-fields" aria-describedby="fieldOrderingHelp">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <th>Order</th>
                            <th>DwC Field</th>
                            <th>Form type</th>
                            <th>Label</th>
                            <th>Layout Class</th>
                            <th>Validation</th>
                            <th>Category</th>
                            <th>Help text</th>
                            <th scope="col"></th>
                        </tr>
                        </thead>
                        <tbody class="small">

                        <g:each in="${fields}" var="field">
                            <tr fieldId="${field.id}" fieldOrder="${field.displayOrder}">
                                <td class="text-muted fw-mono text-nowrap gap-2">
                                    <span class="field-drag-handle me-2" draggable="true" title="Drag to reorder field" aria-label="Drag to reorder field"><i class="bi bi-list" aria-hidden="true"></i></span>
                                    <span class="field-order">${field.displayOrder}</span>
                                </td>
                                <td>
                                    <a href="${createLink(controller: 'templateField', action: 'edit', id: field.id)}">
                                        <strong>${field.fieldType} (${field.fieldTypeClassifier})</strong>
                                    </a>
                                </td>
                                <td>${field.type}</td>
                                <td class="text-muted">${field.label}</td>
                                <td class="text-muted">${field.layoutClass}</td>
                                <td class="text-muted">${field.validationRule}</td>
                                <td>${field.category}</td>
                                <td class="text-center">
                                    <g:if test="${field.helpText}">
                                        <cl:helpText>${field.helpText}</cl:helpText>
                                    </g:if>
                                </td>
                                <td class="text-end flex-nowrap">
                                    <div class="btn-group btn-group-sm">
%{--                                    <button class="btn btn-sm btn-outline-secondary btnEditField imageButton" title="Edit Field" aria-label="Edit Field"><i class="bi bi-pencil-fill" aria-hidden="true"></i></button>--}%
                                        <button class="btn btn-sm btn-light border btnMoveFieldDown" title="Move Field Down" aria-label="Move Field Down"><i class="bi bi-arrow-down" aria-hidden="true"></i></button>
                                        <button class="btn btn-sm btn-light border btnMoveFieldUp" title="Move Field Up" aria-label="Move Field Up"><i class="bi bi-arrow-up" aria-hidden="true"></i></button>
                                        <button class="btn btn-sm btn-light border btnMoveFieldAnywhere" title="Move Field Anywhere" aria-label="Move Field Anywhere"><i class="bi bi-arrows-move" aria-hidden="true"></i></button>
                                        <button class="btn btn-sm btnDeleteField btn-danger" title="Delete Field" aria-label="Delete Field"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="moveFieldModal" tabindex="-1" aria-labelledby="moveFieldModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="moveFieldModalLabel">Move field to position</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <g:hiddenField name="dialogFieldId" id="dialogFieldId"/>
                <div class="mb-3 row">
                    <label for="oldPosition" class="col-sm-6 col-form-label">Old position:</label>
                    <div class="col-sm-6">
                        <g:textField name="oldPosition" id="oldPosition" disabled="true" class="form-control"/>
                    </div>
                </div>
                <div class="row">
                    <label for="newPosition" class="col-sm-6 col-form-label">New position (Order):</label>
                    <div class="col-sm-6">
                        <g:textField name="newPosition" id="newPosition" class="form-control"/>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                <button type="button" class="btn btn-primary" id="btnApplyMove">Move Field</button>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">

    $(document).ready(function() {

        const fieldTable = document.querySelector('.template-fields');
        const fieldManager = fieldTable.closest('main');
        const importForm = fieldManager.querySelector('form[name="fieldImportForm"]');
        const fieldRows = fieldTable.tBodies[0];
        const orderingStatus = document.getElementById('fieldOrderingStatus');
        let draggedRow = null;
        let dropRow = null;
        let dropAfter = false;
        let savingOrder = false;

        fieldRows.querySelectorAll('.field-drag-handle').forEach(function(handle) {
            handle.style.cursor = 'grab';
        });

        function clearDropFeedback() {
            if (dropRow) {
                dropRow.classList.remove('border-top', 'border-bottom', 'border-primary');
            }
            dropRow = null;
        }

        function finishDrag() {
            clearDropFeedback();
            if (draggedRow) {
                draggedRow.classList.remove('opacity-50');
            }
            draggedRow = null;
        }

        function setSavingOrder(saving) {
            savingOrder = saving;
            fieldTable.setAttribute('aria-busy', saving);
            fieldRows.querySelectorAll('.field-drag-handle').forEach(function(handle) {
                handle.draggable = !saving;
            });
            const controls = Array.from(fieldManager.querySelectorAll('button, input'));
            controls.forEach(function(control) {
                if (saving) {
                    control.dataset.orderingDisabled = control.disabled;
                    control.disabled = true;
                } else {
                    control.disabled = control.dataset.orderingDisabled === 'true';
                    delete control.dataset.orderingDisabled;
                }
            });
        }

        fieldManager.addEventListener('click', function(event) {
            if (savingOrder && event.target.closest('a, button')) {
                event.preventDefault();
                event.stopImmediatePropagation();
            }
        }, true);
        importForm.addEventListener('submit', function(event) {
            if (savingOrder) {
                event.preventDefault();
            }
        });

        fieldRows.addEventListener('dragstart', function(event) {
            const handle = event.target.closest('.field-drag-handle');
            if (savingOrder || !handle) {
                event.preventDefault();
                return;
            }
            draggedRow = handle.closest('tr');
            event.dataTransfer.effectAllowed = 'move';
            event.dataTransfer.setData('text/plain', draggedRow.getAttribute('fieldId'));
            event.dataTransfer.setDragImage(draggedRow, 0, 0);
            draggedRow.classList.add('opacity-50');
        });

        fieldRows.addEventListener('dragover', function(event) {
            if (!draggedRow || savingOrder) {
                return;
            }
            const row = event.target.closest('tr');
            clearDropFeedback();
            if (!row || row === draggedRow || row.parentNode !== fieldRows) {
                return;
            }
            event.preventDefault();
            event.dataTransfer.dropEffect = 'move';
            const bounds = row.getBoundingClientRect();
            dropAfter = event.clientY > bounds.top + bounds.height / 2;
            dropRow = row;
            row.classList.add(dropAfter ? 'border-bottom' : 'border-top', 'border-primary');
        });

        fieldRows.addEventListener('dragleave', function(event) {
            if (!fieldRows.contains(event.relatedTarget)) {
                clearDropFeedback();
            }
        });
        fieldRows.addEventListener('dragend', finishDrag);

        fieldRows.addEventListener('drop', function(event) {
            if (!draggedRow || !dropRow || savingOrder) {
                finishDrag();
                return;
            }
            event.preventDefault();
            const originalRows = Array.from(fieldRows.rows);
            fieldRows.insertBefore(draggedRow, dropAfter ? dropRow.nextSibling : dropRow);
            finishDrag();
            const reorderedRows = Array.from(fieldRows.rows);
            if (reorderedRows.every(function(row, index) { return row === originalRows[index]; })) {
                return;
            }

            setSavingOrder(true);
            //orderingStatus.textContent = 'Saving field order...';
            $.ajax({
                type: 'POST',
                url: "${createLink(controller: 'template', action: 'reorderFields', id: templateInstance.id)}",
                contentType: 'application/json',
                dataType: 'json',
                data: JSON.stringify({fieldIds: reorderedRows.map(function(row) { return row.getAttribute('fieldId'); })})
            }).done(function(data) {
                data.fields.forEach(function(field, index) {
                    const row = reorderedRows[index];
                    row.setAttribute('fieldOrder', field.displayOrder);
                    row.querySelector('.field-order').textContent = field.displayOrder;
                });
                //orderingStatus.textContent = 'Field order saved.';
                // appendAlert('Field order saved.', 'success');
                bvp.notification('Field order saved.', 'success', 4000);
            }).fail(function(xhr) {
                originalRows.forEach(function(row) { fieldRows.appendChild(row); });
                //orderingStatus.textContent = 'Field order could not be saved.';
                // appendAlert('Field order could not be saved.', 'danger');
                bvp.notification('Field order could not be saved.', 'danger', 4000);
                bvp.alert(xhr.responseJSON && xhr.responseJSON.message
                    ? xhr.responseJSON.message
                    : 'Unable to save field order. Refresh the page to check the saved order before trying again.');
            }).always(function() {
                setSavingOrder(false);
            });
        });

        $(".btnMoveFieldUp").click(function(e) {
            e.preventDefault();
            var fieldId = $(this).parents("[fieldId]").attr('fieldId');
            if (fieldId) {
                window.location.href = "${createLink(controller: 'template', action: 'moveFieldUp')}?fieldId=" + fieldId;
            }
        });

        $(".btnMoveFieldDown").click(function(e) {
            e.preventDefault();
            var fieldId = $(this).parents("[fieldId]").attr('fieldId');
            if (fieldId) {
                window.location.href = "${createLink(controller: 'template', action: 'moveFieldDown')}?fieldId=" + fieldId;
            }
        });

        var moveFieldModal = new bootstrap.Modal(document.getElementById('moveFieldModal'));

        $(".btnMoveFieldAnywhere").click(function(e) {
            e.preventDefault();
            var fieldId = $(this).parents("[fieldId]").attr('fieldId');
            if (fieldId) {
                $("#oldPosition").val($(this).parents("[fieldOrder]").attr("fieldOrder"));
                $("#dialogFieldId").val(fieldId);
                moveFieldModal.show();
            }
        });

        $("#btnApplyMove").click(function(e) {
            e.preventDefault();
            var fieldId = $("#dialogFieldId").val();
            var newPosition = $("#newPosition").val();
            window.location.href = "${createLink(controller: 'template', action: 'moveFieldToPosition', id: templateInstance.id)}?fieldId=" + fieldId + "&newOrder=" + newPosition
        });

        $("#btnCleanUpOrdering").click(function(e) {
            e.preventDefault();
            window.location.href = "${createLink(controller: 'template', action: 'cleanUpOrdering', id: templateInstance.id)}";
        });

        $("#btnAddField").click(function(e) {
            e.preventDefault();
            var options = {
                title:"Add field to template",
                url:"${createLink(action: 'addTemplateFieldFragment', id: templateInstance.id)}",
                onClose : function() { }
            };

            bvp.showModal(options);
        });

        $(".btnDeleteField").click(function(e) {
            e.preventDefault();
            var fieldId = $(this).parents("[fieldId]").attr("fieldId");
            if (fieldId) {
                bvp.confirm("Are you sure you wish to delete this field from the template?", function() {
                    window.location.href = "${createLink(controller: 'template', action: 'deleteField', id: templateInstance.id)}?fieldId=" + fieldId;
                });
            }
        });

        $(".btnEditField").click(function(e) {
            e.preventDefault();
            var fieldId = $(this).parents("[fieldId]").attr("fieldId");
            if (fieldId) {
                window.location.href = "${createLink(controller: 'templateField', action: 'edit')}/" + fieldId;
            }
        });

        $("#btnPreviewTemplate").click(function(e) {
            e.preventDefault();
            window.open("${createLink(controller: 'template', action: 'preview', id: templateInstance.id)}", "TemplatePreview");
        });

        $("#btnExportAsCSV").click(function(e) {
            e.preventDefault();
            window.open("${createLink(controller: 'template', action: 'exportFieldsAsCSV', id: templateInstance.id)}", "CSVExport");
        });

        $("#btnImportFromCSV").click(function(e) {
            e.preventDefault();
            bvp.confirm("This will remove all existing fields, and replace them with the contents of the selected file. Are you sure?", function() {
                $(importForm).submit();
            });
        });

        bvp.bindTooltips(".fieldHelp");


        $('#btnSaveField').click(function (e) {
            e.preventDefault();
        });

    });

</asset:script>
</body>
</html>
