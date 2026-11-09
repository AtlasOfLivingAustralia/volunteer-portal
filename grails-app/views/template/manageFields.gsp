<%@ page import="au.org.ala.volunteer.FieldDefinitionType; au.org.ala.volunteer.Project" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="admin.label" default="Administration"/></title>
</head>

<body class="admin">
<div class="container">
    <cl:headerContent
            title="${message(code: 'default.manageTemplateFields.label', default: 'Manage Template Fields')} - ${templateInstance.name}"  selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'admin', action: 'index'), label: 'Administration'],
                    [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: "Manage Templates")],
                    [link: createLink(controller: 'template', action: 'edit', id: templateInstance.id), label: message(code: 'default.edit.label', args: ['Template'])]
            ]
        %>
    </cl:headerContent>

    <div class="card">
        <div class="card-body">
            <g:uploadForm action="importFieldsFromCSV" controller="template">
            <div class="row align-items-center">
                <g:hiddenField name="id" value="${templateInstance.id}"/>
                <div class="col-md-6 mb-3 mb-md-0">
                    <div class="input-group">
                        <input type="file" class="form-control" id="uploadFile" name="uploadFile" accept=".csv,text/csv,text/plain"/>
                        <button class="btn btn-sm btn-secondary" id="btnImportFromCSV">Import from CSV</button>
                    </div>
                </div>
                <div class="col-md-6 d-flex gap-2 flex-wrap">
                    <button class="btn btn-sm btn-primary" id="btnAddField">
                        <i class="fa fa-plus me-1"></i>Add field
                    </button>
                    <button class="btn btn-sm btn-secondary" id="btnCleanUpOrdering"><i class="fa fa-indent me-1"></i> Clean up ordering</button>
                    <button class="btn btn-sm btn-outline-secondary" id="btnPreviewTemplate"><i class="fa fa-tv me-1"></i> Preview Template</button>
                    <button class="btn btn-sm btn-outline-secondary" id="btnExportAsCSV"><i class="fa fa-download me-1"></i> Export as CSV</button>
                </div>

            </div>
            </g:uploadForm>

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
                        <tbody>

                        <g:each in="${fields}" var="field">
                            <tr fieldId="${field.id}" fieldOrder="${field.displayOrder}">
                                <td class="text-end text-muted fw-mono text-nowrap">
                                    <span class="field-drag-handle me-2" draggable="true" title="Drag to reorder field" aria-label="Drag to reorder field"><i class="fa fa-bars" aria-hidden="true"></i></span>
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
%{--                                    <button class="btn btn-sm btn-outline-secondary btnEditField imageButton" title="Edit Field"><i class="fa fa-pencil"></i></button>--}%
                                        <button class="btn btn-sm btn-light border btnMoveFieldDown" title="Move Field Down"><i class="fa fa-arrow-down"></i></button>
                                        <button class="btn btn-sm btn-light border btnMoveFieldUp" title="Move Field Up"><i class="fa fa-arrow-up"></i></button>
                                        <button class="btn btn-sm btn-light border btnMoveFieldAnywhere" title="Move Field Anywhere"><i class="fa fa-arrows"></i></button>
                                        <button class="btn btn-sm btnDeleteField btn-danger" title="Delete Field"><i class="fa fa-times"></i></button>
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
        const fieldManager = fieldTable.closest('.container');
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
            controls.push(document.getElementById('btnApplyMove'));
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
        fieldManager.querySelector('form').addEventListener('submit', function(event) {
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
                appendAlert('Field order saved.', 'success');
            }).fail(function(xhr) {
                originalRows.forEach(function(row) { fieldRows.appendChild(row); });
                //orderingStatus.textContent = 'Field order could not be saved.';
                appendAlert('Field order could not be saved.', 'danger');
                bvp.alert(xhr.responseJSON && xhr.responseJSON.message
                    ? xhr.responseJSON.message
                    : 'Unable to save field order. Refresh the page to check the saved order before trying again.');
            }).always(function() {
                setSavingOrder(false);
            });
        });

        const domainAlertContainer = $('#domain-alert-container');
        const domainAlertContent = domainAlertContainer.html();

        const appendAlert = (message, type) => {
            const applyAlertContent = (alert) => {
                const alertTitle = alert.find('#alert-title');
                const alertDescription = alert.find('#alert-description');

                if (type === 'success') {
                    alertTitle.text('Success');
                } else if (type === 'danger') {
                    alertTitle.text('Error');
                }

                alertDescription.text(message);
            };

            let domainAlert = domainAlertContainer.find('#domain-alert');

            if (domainAlert.length) {
                // Existing alert: replace style and show it.
                domainAlert.removeClass('alert-danger alert-success');
                domainAlert.addClass('alert-' + type);
                applyAlertContent(domainAlert);
                domainAlert.removeClass('hide').addClass('show');
                return;
            }

            // Missing alert: recreate from template content, then show and style it.
            domainAlertContainer.html(domainAlertContent);
            domainAlert = domainAlertContainer.find('#domain-alert');
            domainAlert.removeClass('alert-danger alert-success');
            domainAlert.addClass('alert-' + type);
            applyAlertContent(domainAlert);
            domainAlert.removeClass('hide').addClass('show');
        };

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
                $("form").submit();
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
