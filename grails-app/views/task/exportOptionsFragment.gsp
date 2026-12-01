<p class="text-muted small mb-3">Select an export format based on your project structure:</p>

<div class="d-grid gap-3">
    <!-- Option 1: Single CSV -->
    <label class="card border rounded-3 p-3 cursor-pointer position-relative export-option" for="optionsExportCSV">
        <div class="d-flex align-items-start gap-3">
            <input class="form-check-input mt-1 flex-shrink-0" type="radio" name="exportFormat" id="optionsExportCSV" value="csv" checked>
            <div>
                <div class="d-flex align-items-center gap-2 flex-wrap mb-1">
                    <span class="fw-semibold text-dark">Single de-normalised CSV file</span>
                    <span class="badge bg-primary-subtle text-primary rounded">Specimen Labels &amp; Camera Traps</span>
                </div>
                <p class="text-muted small mb-0">
                    Exports a single flat CSV. Repeating fields get individual columns with an index suffix (e.g., <code>recordedBy_0</code>, <code>recordedBy_1</code>).
                </p>
            </div>
        </div>
    </label>

    <!-- Option 2: ZIP Archive -->
    <label class="card border rounded-3 p-3 cursor-pointer position-relative export-option" for="optionsExportZip">
        <div class="d-flex align-items-start gap-3">
            <input class="form-check-input mt-1 flex-shrink-0" type="radio" name="exportFormat" id="optionsExportZip" value="zip">
            <div>
                <div class="d-flex align-items-center gap-2 flex-wrap mb-1">
                    <span class="fw-semibold text-dark">ZIP archive (Relational CSVs)</span>
                    <span class="badge bg-secondary-subtle text-secondary-emphasis rounded">Field Diaries &amp; Notebooks</span>
                </div>
                <p class="text-muted small mb-0">
                    A compressed archive of multiple CSV files—one per one-to-many relationship—linked by a <code>task_id</code>. Ideal for large numbers of repeating fields.
                </p>
            </div>
        </div>
    </label>
</div>

<!-- Modal Footer -->
<div class="modal-footer border-top-0 pt-2">
    <button type="button" class="btn btn-outline-secondary" id="btnCancelExport" data-bs-dismiss="modal">Cancel</button>
    <button type="button" class="btn btn-primary px-4" id="btnExportTasks">
        Export
    </button>
</div>

%{--<div class="row">--}%
%{--    <div class="col-md-12">--}%
%{--        <strong>Select an export format</strong>--}%

%{--        <div class="input-group">--}%
%{--            <label class="radio" style="margin-left: 20px;">--}%
%{--                <input type="radio" name="optionsExport" id="optionsExportCSV" value="csv" checked>--}%
%{--                <strong>Single de-normalised CSV file</strong>--}%
%{--            </label>--}%
%{--            <p>--}%
%{--                Export will be a single CSV file. Repeating fields will have their own column each with a record index--}%
%{--                suffix (e.g. recordedBy_0, recordedBy_1).--}%
%{--                This is probably the most appropriate choice for <b>specimen label</b> transcriptions.--}%
%{--            </p>--}%

%{--            <label class="radio" style="margin-left: 20px;">--}%
%{--                <input type="radio" name="optionsExport" id="optionsExportZip" value="zip">--}%
%{--                <strong>ZIP file</strong>--}%
%{--            </label>--}%
%{--            <p>--}%
%{--                A compressed archive of multiple flat CSV files, one for each one-to-many relationship. Files are linked--}%
%{--                by a task id. This would be most suitable for <b>field diaries</b> and <b>notebooks</b> with large--}%
%{--                numbers of repeating fields.--}%
%{--            </p>--}%
%{--        </div>--}%

%{--        <div class="d-flex gap-2">--}%
%{--            <button id="btnCancelExport" class="btn btn-secondary">Close</button>--}%
%{--            <button id="btnExportTasks" class="btn btn-primary">Export</button>--}%
%{--        </div>--}%
%{--    </div>--}%
%{--</div>--}%

<script type="text/javascript">

    $("#btnCancelExport").click(function (e) {
        e.preventDefault();
        bvp.hideModal();
    });

    $("#btnExportTasks").click(function (e) {
        e.preventDefault();
        var format = $("input:radio[name='optionsExport']:checked").val();
        var url = "${createLink(controller:'project', action:'exportCSV', id: projectId, params:[validated: exportCriteria == 'validated', transcribed: exportCriteria=='transcribed']).encodeAsJavaScript()}&exportFormat=" + format;
        window.location = url;
    });

</script>