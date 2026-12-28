<%@ page import="au.org.ala.volunteer.Project; au.org.ala.volunteer.Picklist; au.org.ala.volunteer.DarwinCoreField" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="picklists">
    <g:set var="entityName" value="${message(code: 'picklist.label', default: 'Picklist')}"/>
    <title><cl:pageTitle title="${message(code: 'default.picklists.label', default: 'Manage Picklists')}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.picklists.label', default: 'Manage Picklists')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.picklists.label', default: 'Manage Picklists')}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<div id="manage-picklists">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Select a collection code and picklist to view or edit its entries.</p>
                <p class="mb-0">Picklist entries can be entered as CSV, uploaded from a file, sorted, or reversed before saving.</p>
            </div>
        </div>
    </div>

    <div class="card shadow-sm mb-4">
        <g:form method="post" name="picklist-form" id="picklist-form">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Picklist details</h2>
            <div class="card-body">
                <div class="row">
                    <g:hiddenField name="id" value="${params.id}"/>
                    <g:hiddenField name="pendingPicklistName" id="pendingPicklistName" value="${params.pendingPicklistName}"/>
                    <g:hiddenField name="pendingPicklistClassifier" id="pendingPicklistClassifier" value="${params.pendingPicklistClassifier}"/>

                    <div class="mb-3">
                        <label class="form-label fw-semibold" for="institutionCode">Collection Code</label>
                        <div class="input-group">
                            <g:select id="institutionCode" name="institutionCode" class="form-select"
                                      from="${collectionCodeOptions}"
                                      optionKey="code"
                                      optionValue="label"
                                      noSelection="${[(collectionCodeNoSelectionValue):'- Select a Collection Code -']}"
                                      value="${institutionCode}"/>
                            <button id="btnAddCollectionCode" type="button" class="btn btn-sm btn-primary">
                                <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add collection code
                            </button>
                        </div>
                    </div>

                    <div class="mb-3">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="form-label fw-semibold mb-0" for="picklistId">Picklist</label>
                            <button id="toggle-create-picklist" type="button" class="btn btn-link btn-sm p-0 text-decoration-none"
                                    data-bs-toggle="collapse" data-bs-target="#create-picklist-collapse"
                                    aria-expanded="false" aria-controls="create-picklist-collapse">Create new picklist</button>
                        </div>
                        <g:select id="picklistId" name="picklistId" class="form-select"
                                  from="${picklistInstanceList}"
                                  optionKey="id" optionValue="uiLabel"
                                  noSelection="['':'- Select a Picklist -']"
                                  value="${params.picklistId}"/>

                        <div class="collapse mt-2" id="create-picklist-collapse">
                            <div class="card card-body bg-light border">
                                <div class="mb-2">
                                    <label class="form-label fw-semibold mb-1" for="new-picklist-field">Darwin Core field</label>
                                    <g:select name="new-picklist-field" id="new-picklist-field" class="form-select" from="${DarwinCoreField.values().sort({ it.name() })}"/>
                                </div>
                                <div class="mb-2">
                                    <label class="form-label fw-semibold mb-1" for="new-picklist-classifier">Classifier (optional)</label>
                                    <input name="new-picklist-classifier" id="new-picklist-classifier" type="text" class="form-control" maxlength="255" autocomplete="off"/>
                                </div>
                                <div id="new-picklist-error" class="text-danger small d-none mb-2"></div>
                                <div class="small text-muted mb-3">
                                    New picklist scope:
                                    <span id="new-picklist-scope" class="fw-semibold">${institutionCode ? institutionCode : 'Global (no collection code)'}</span>
                                </div>
                                <div class="d-flex gap-2">
                                    <button id="create-picklist-button" type="button" class="btn btn-sm btn-primary">Use for this list</button>
                                    <button id="cancel-create-picklist-button" type="button" class="btn btn-sm btn-outline-secondary">Cancel</button>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold" for="picklist">
                            <g:message code="picklist.paste.here.label"
                                       default="CSV List"/>
                        </label>
                        <blockquote>
                            <i class="bi bi-info-lg me-2" aria-hidden="true"></i> Paste csv list here. Each line should take the format <span class="font-monospace fs-7">'&lt;value&gt;'[,&lt;optional key&gt;]</span>
                        </blockquote>
                        <div class="d-flex justify-content-between align-items-center my-1 gap-2 flex-wrap">
                            <div class="d-flex gap-2 flex-wrap">
                                <div class="btn-group btn-group-sm" role="group" aria-label="File actions">
                                    <a href="#picklistModal" id="upload-picklist-file" role="button" class="btn btn-outline-secondary"
                                       data-bs-toggle="modal">Upload CSV</a>
                                    <g:actionSubmit id="download-picklist-button" class="btn btn-outline-secondary" name="download.picklist"
                                                    value="Download CSV"
                                                    action="download"/>
                                </div>
                                <div class="btn-group btn-group-sm" role="group" aria-label="List order actions">
                                    <button id="sort-button" type="button" class="btn btn-outline-secondary" title="Sort list A to Z" aria-label="Sort list A to Z">Sort A–Z</button>
                                    <button id="reverse-button" type="button" class="btn btn-outline-secondary" title="Reverse list order" aria-label="Reverse list order">Reverse</button>
                                </div>
                            </div>
                            <div class="d-flex align-items-center gap-2 ms-auto">
                                <span id="picklist-modified-badge" class="badge badge--lightblue border border-primary d-none">Modified</span>
                                <button id="revert-textarea-button" type="button" class="btn btn-sm btn-outline-secondary" disabled>Revert</button>
                            </div>
                        </div>
                        <g:textArea class="form-control font-monospace fs-7" name="picklist" rows="25" value="${picklistData}"/>
                        <span class="form-text"></span>
                    </div>
                </div>
            </div>
        </g:form>
    </div>

    <div class="d-flex align-items-center gap-3 mt-4">
        <g:actionSubmit id="upload-picklist-button"
                        disabled="${(picklistData?.getBytes('UTF-8')?.length ?: 0) > (grailsApplication.config.getProperty('bvp.maxPostSize', Long) ?: 2097152)}"
                        class="btn btn-primary" name="upload.picklist"
                        value="${message(code: 'save.picklist.label', default: 'Save')}"
                        action="uploadCsvData"/>
    </div>

    <!-- Upload Picklist File Modal -->
    <div id="picklistModal" class="modal fade" tabindex="-1" role="dialog" aria-labelledby="picklistModalLabel"
         aria-hidden="true">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <g:uploadForm action="uploadCsvFile">
                    <g:hiddenField name="id" value="${params.id}"/>
                    <g:hiddenField name="pendingPicklistName" id="upPendingPicklistName" value="${params.pendingPicklistName}"/>
                    <g:hiddenField name="pendingPicklistClassifier" id="upPendingPicklistClassifier" value="${params.pendingPicklistClassifier}"/>
                    <div class="modal-header">
                        <h3 id="picklistModalLabel">Upload picklist file</h3>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>

                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="upPicklistId">Picklist</label>
                            <g:select id="upPicklistId" class="form-select" name="picklistId" from="${picklistInstanceList}" optionKey="id"
                                      optionValue="uiLabel" value="${params.picklistId}"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="upInstitutionCode">Collection Code</label>
                            <g:select id="upInstitutionCode" class="form-select" name="institutionCode"
                                      from="${collectionCodeOptions}" optionKey="code" optionValue="label"
                                      value="${institutionCode}"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="picklistFile">Picklist file</label>
                            <input type="file" class="form-control" id="picklistFile" name="picklistFile" accept=".csv,text/csv,text/plain"/>
                        </div>
                    </div>

                    <div class="modal-footer">
                        <button type="button" class="btn btn-sm btn-secondary" data-bs-dismiss="modal" aria-hidden="true">Close</button>
                        <input class="btn btn-sm btn-primary" type="submit"/>
                    </div>
                </g:uploadForm>
            </div>
        </div>
    </div>
</div>
<asset:javascript src="underscore" asset-defer="" />
<asset:script type="text/javascript">

    $(document).ready(function() {

        $("#btnAddCollectionCode").click(function(e) {
            e.preventDefault();
            bvp.newCollectionCode = "";
            bvp.showModal({
                id: 'add-collection-code-modal',
                title:'Create picklist collection code',
                url: "${createLink(controller: 'picklist', action: 'addCollectionCodeFragment').encodeAsJavaScript()}",
                onClose: function() {
                    if (bvp.newCollectionCode) {
                        // Add item to list...
                        var select = $("#institutionCode, #upInstitutionCode");
                        select.append(
                            $('<option></option>').val(bvp.newCollectionCode).html(bvp.newCollectionCode)
                        );
                        select.val(bvp.newCollectionCode);
                        $('#institutionCode').trigger('change');
                    }
                }
            });
        });

        $('#upload-picklist-file').click(function(e) {
            var modal = $('#picklistModal');
            var form = $('#picklist-form');
            var selectedPicklist = form.find('#picklistId').val();
            var pendingName = form.find('#pendingPicklistName').val();
            var pendingClassifier = form.find('#pendingPicklistClassifier').val();
            var uploadPicklistSelect = modal.find('#upPicklistId');

            uploadPicklistSelect.find('option[value="' + pendingPicklistValue + '"]').remove();
            modal.find('#upPendingPicklistName').val(pendingName);
            modal.find('#upPendingPicklistClassifier').val(pendingClassifier);

            if (selectedPicklist === pendingPicklistValue && pendingName) {
                var pendingLabel = pendingName + (pendingClassifier ? (' (' + pendingClassifier + ')') : '') + ' [new]';
                uploadPicklistSelect.append($('<option></option>').val(pendingPicklistValue).text(pendingLabel));
            }

            modal.find('#upPicklistId').val(selectedPicklist);
            modal.find('#upInstitutionCode').val(form.find('#institutionCode').val());
        });

        var maxSize = ${grailsApplication.config.getProperty('bvp.maxPostSize', Long) ?: 2097152};
        var picklistOptionsUrl = "${createLink(controller: 'picklist', action: 'picklistsForInstitution')}";
        var picklistCsvUrl = "${createLink(controller: 'picklist', action: 'picklistCsv')}";
        var collectionCodeNoSelectionValue = "${collectionCodeNoSelectionValue}";
        var pendingPicklistValue = '__pending_picklist__';
        var $picklistTextarea = $('#picklist');
        var $picklistSelect = $('#picklistId');
        var $uploadPicklistSelect = $('#upPicklistId');
        var $institutionSelect = $('#institutionCode');
        var $pendingPicklistName = $('#pendingPicklistName');
        var $pendingPicklistClassifier = $('#pendingPicklistClassifier');
        var savedSnapshot = $picklistTextarea.val() || '';
        var lastSelectedPicklistId = $picklistSelect.val() || '';
        var lastSelectedInstitutionCode = $institutionSelect.val() || '';

        function hasPendingPicklist() {
            return !!($pendingPicklistName.val() || '').trim();
        }

        function clearPendingPicklist() {
            $pendingPicklistName.val('');
            $pendingPicklistClassifier.val('');
            $picklistSelect.find('option[value="' + pendingPicklistValue + '"]').remove();
        }

        function getSelectedCollectionScopeLabel() {
            var value = $institutionSelect.val();
            if (value === '') return 'Global (no collection code)';
            if (value === collectionCodeNoSelectionValue) return 'Not selected';
            return value;
        }

        function updateCreateScopeLabel() {
            $('#new-picklist-scope').text(getSelectedCollectionScopeLabel());
        }

        function resetCreatePicklistForm() {
            $('#new-picklist-field').removeClass('is-invalid');
            $('#new-picklist-classifier').val('');
            $('#new-picklist-error').addClass('d-none').text('');
        }

        function isDirty() {
            return ($picklistTextarea.val() || '') !== savedSnapshot;
        }

        function updateDirtyState() {
            var dirty = isDirty();
            $('#picklist-modified-badge').toggleClass('d-none', !dirty);
            $('#revert-textarea-button').prop('disabled', !dirty);
            syncPicklistActionState();
        }

        function setSnapshotToCurrent() {
            savedSnapshot = $picklistTextarea.val() || '';
            updateDirtyState();
        }

        function updatePicklistOptions(selectedPicklistId, forceClearSelection) {
            var institutionCode = $institutionSelect.val();
            $.getJSON(picklistOptionsUrl, {institutionCode: institutionCode}).done(function(resp) {
                var picklists = resp && resp.picklists ? resp.picklists : [];
                var currentSelection = forceClearSelection ? '' : (selectedPicklistId || $picklistSelect.val());
                var hasSelected = false;

                var mainSelect = $picklistSelect;
                mainSelect.empty().append($('<option></option>').val('').text('- Select a Picklist -'));

                var uploadSelect = $uploadPicklistSelect;
                uploadSelect.empty();

                $.each(picklists, function(_, picklist) {
                    var value = String(picklist.id);
                    if (value === String(currentSelection)) {
                        hasSelected = true;
                    }
                    mainSelect.append($('<option></option>').val(value).text(picklist.uiLabel));
                    uploadSelect.append($('<option></option>').val(value).text(picklist.uiLabel));
                });

                if (hasSelected) {
                    mainSelect.val(String(currentSelection));
                    uploadSelect.val(String(currentSelection));
                } else {
                    clearPendingPicklist();
                    mainSelect.val('');
                    uploadSelect.val(uploadSelect.find('option:first').val() || '');
                    lastSelectedPicklistId = '';
                    $picklistTextarea.val('');
                    setSnapshotToCurrent();
                }

                syncPicklistActionState();
            });
        }

        function loadPicklistCsv(picklistId) {
            return $.getJSON(picklistCsvUrl, {picklistId: picklistId, institutionCode: $institutionSelect.val()});
        }

        $institutionSelect.change(function() {
            var nextInstitutionCode = $institutionSelect.val() || '';
            var applyInstitutionCodeChange = function() {
                lastSelectedInstitutionCode = nextInstitutionCode;
                $institutionSelect.val(nextInstitutionCode);
                updateCreateScopeLabel();
                $picklistSelect.val('');
                $uploadPicklistSelect.val('');
                $picklistTextarea.val('');
                setSnapshotToCurrent();
                updatePicklistOptions('', true);
            };

            if (isDirty()) {
                $institutionSelect.val(lastSelectedInstitutionCode);
                bvp.confirmSafe('You have unsaved changes. Discard them and change collection code?', applyInstitutionCodeChange);
                return;
            }

            applyInstitutionCodeChange();
        });

        function syncPicklistActionState() {
            var selectedValue = $picklistSelect.val();
            var hasRealPicklist = !!selectedValue && selectedValue !== pendingPicklistValue;
            var canSave = hasRealPicklist || hasPendingPicklist();
            $('#download-picklist-button').prop('disabled', !hasRealPicklist);
            $('#upload-picklist-button').prop('disabled', !canSave || byteLength($picklistTextarea.val()) > maxSize);
        }

        function loadSelectedPicklistIntoTextarea(picklistId) {
            if (!picklistId) {
                $picklistTextarea.val('');
                setSnapshotToCurrent();
                lastSelectedPicklistId = '';
                return;
            }

            if (picklistId === pendingPicklistValue) {
                $picklistTextarea.val('');
                setSnapshotToCurrent();
                lastSelectedPicklistId = pendingPicklistValue;
                return;
            }

            loadPicklistCsv(picklistId).done(function(resp) {
                if (!resp || !resp.success) {
                    return;
                }
                $picklistTextarea.val(resp.csvData || '');
                lastSelectedPicklistId = String(picklistId);
                $uploadPicklistSelect.val(String(picklistId));
                setSnapshotToCurrent();
            });
        }

        $picklistTextarea.on('input change', updateDirtyState);

        $picklistSelect.change(function() {
            var nextPicklistId = $(this).val() || '';
            if (nextPicklistId === lastSelectedPicklistId) {
                return;
            }

            var applyPicklistSwitch = function() {
                $picklistSelect.val(nextPicklistId);
                if (nextPicklistId !== pendingPicklistValue) {
                    clearPendingPicklist();
                }
                syncPicklistActionState();
                loadSelectedPicklistIntoTextarea(nextPicklistId);
            };

            if (isDirty()) {
                $picklistSelect.val(lastSelectedPicklistId);
                bvp.confirmSafe('You have unsaved changes. Discard them and switch picklist?', applyPicklistSwitch);
                return;
            }

            applyPicklistSwitch();
        });

        $('#revert-textarea-button').click(function() {
            $picklistTextarea.val(savedSnapshot);
            updateDirtyState();
        });

        var createPicklistCollapse = bootstrap.Collapse.getOrCreateInstance(document.getElementById('create-picklist-collapse'), {toggle: false});

        $('#cancel-create-picklist-button').click(function() {
            createPicklistCollapse.hide();
            resetCreatePicklistForm();
        });

        $('#create-picklist-button').click(function() {
            var $fieldInput = $('#new-picklist-field');
            var fieldName = ($fieldInput.val() || '').trim();
            var classifier = ($('#new-picklist-classifier').val() || '').trim();
            if (!fieldName) {
                $fieldInput.addClass('is-invalid');
                $('#new-picklist-error').removeClass('d-none').text('Darwin Core field is required');
                return;
            }

            $fieldInput.removeClass('is-invalid');
            $('#new-picklist-error').addClass('d-none').text('');
            var pendingLabel = fieldName + (classifier ? (' (' + classifier + ')') : '') + ' [new]';

            var applyPendingPicklistSelection = function() {
                clearPendingPicklist();
                $pendingPicklistName.val(fieldName);
                $pendingPicklistClassifier.val(classifier);
                $picklistSelect.append($('<option></option>').val(pendingPicklistValue).text(pendingLabel));
                $picklistSelect.val(pendingPicklistValue);
                $uploadPicklistSelect.val($uploadPicklistSelect.find('option:first').val() || '');
                $picklistTextarea.val('');
                lastSelectedPicklistId = pendingPicklistValue;
                setSnapshotToCurrent();
                syncPicklistActionState();
                createPicklistCollapse.hide();
                resetCreatePicklistForm();
            };

            if (isDirty()) {
                bvp.confirmSafe('You have unsaved changes. Discard them and switch to the new picklist?', applyPendingPicklistSelection);
                return;
            }

            applyPendingPicklistSelection();
        });

        $('#create-picklist-collapse').on('hidden.bs.collapse', resetCreatePicklistForm);
        $('#create-picklist-collapse').on('shown.bs.collapse', function() { $('#new-picklist-field').trigger('focus'); });

        updateCreateScopeLabel();
        syncPicklistActionState();

        $('#sort-button').click(function() {
            var lines = _.compact($picklistTextarea.val().split(/\r?\n/));
            var sortable = _.map(lines, function(line) {
                var trimmed = line.trim();
                var key = trimmed;
                if (!trimmed) return {line: line, key: key};

                if (trimmed.charAt(0) === '"' || trimmed.charAt(0) === "'") {
                    var quote = trimmed.charAt(0);
                    var end = trimmed.indexOf(quote, 1);
                    if (end > 0) {
                        key = trimmed.substring(1, end);
                    }
                } else {
                    var comma = trimmed.indexOf(',');
                    key = comma >= 0 ? trimmed.substring(0, comma) : trimmed;
                }

                return {line: line, key: key.toLowerCase()};
            });

            var sorted = _.pluck(_.sortBy(sortable, 'key'), 'line');
            $picklistTextarea.val(sorted.join('\n'));
            updateDirtyState();
        });

        $('#reverse-button').click(function() {
            var lines = _.compact($picklistTextarea.val().split(/\r?\n/).reverse());
            $picklistTextarea.val(lines.join('\n'));
            updateDirtyState();
        });
    });

    function byteLength(str) {
        // returns the byte length of an utf8 string
        var s = str.length;
        for (var i=str.length-1; i>=0; i--) {
            var code = str.charCodeAt(i);
            if (code > 0x7f && code <= 0x7ff) s++;
            else if (code > 0x7ff && code <= 0xffff) s+=2;
            if (code >= 0xDC00 && code <= 0xDFFF) i--; //trail surrogate
        }
        return s;
    }


</asset:script>
</body>
</html>
