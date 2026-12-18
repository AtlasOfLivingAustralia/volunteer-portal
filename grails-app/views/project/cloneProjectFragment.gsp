<g:form action="cloneProject" params="[projectId: project.id]">

    <p class="text-body-secondary mb-3">
        Create a new expedition based on <strong class="text-body">LanguageLibrary</strong>.
        Enter a name below and select <strong>Clone Expedition</strong> to continue.
    </p>

    <div class="mb-4">
        <label for="expeditionName" class="form-label fw-medium">
            New expedition name <span class="text-danger" aria-hidden="true">*</span>
        </label>
%{--        <input type="text" class="form-control" id="newExpeditionName" name="newExpeditionName" --}%
%{--               value="Copy of LanguageLibrary" required>--}%
        <g:textField name="newName" id="expeditionName" class="form-control" value="Copy of ${project?.name}" required="required"/>
        <div class="form-text">
            Choose a unique name so you can easily distinguish the cloned expedition.
        </div>
    </div>

    <div>
        <div class="small fw-semibold text-uppercase text-body-secondary mb-2">
            Fields that will be copied
        </div>
        <div class="card bg-body-tertiary border-0">
            <div class="card-body py-3">
                <div class="row row-cols-1 row-cols-md-2 g-2 small">
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Description</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Banner/Background Image(s)</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Template</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Expedition type</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Tags</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Picklist Collection Code</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Tutorial Information (but not linked Tutorials)</span>
                    </div>
                    <div class="col d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Map settings</span>
                    </div>
                    <div class="col-md-12 d-flex align-items-center gap-2">
                        <i class="bi bi-check2 text-success flex-shrink-0" aria-hidden="true"></i>
                        <span>Task/transcription settings (including task field definitions)</span>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal-footer border-top-0 pt-2">
        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
            Cancel
        </button>
        <button type="submit" class="btn btn-primary">
            <i class="bi bi-copy me-1" aria-hidden="true"></i>
            Clone Expedition
        </button>
    </div>



%{--    <div class="form-group">--}%
%{--        <p class="">This will create a copy of the expedition <b>'${project.name}'</b>.</p>--}%
%{--        <p>Enter a new name for the expedition and click the 'Clone expedition' button.</p>--}%
%{--        <p>This will copy the following fields:</p>--}%
%{--        <ul>--}%
%{--            <li>Description</li>--}%
%{--            <li>Banner/Background Image(s)</li>--}%
%{--            <li>Template</li>--}%
%{--            <li>Expedition type</li>--}%
%{--            <li>Tags</li>--}%
%{--            <li>Picklist Institution</li>--}%
%{--            <li>Tutorial info</li>--}%
%{--            <li>Map settings</li>--}%
%{--            <li>Task/transcription settings (including task field definitions)</li>--}%
%{--        </ul>--}%
%{--    </div>--}%

%{--    <div class="form-group">--}%
%{--        <label for="newName" class="form-label fw-semibold">New expedition name:</label>--}%
%{--        <g:textField name="newName" id="expeditionName" class="form-control" value="Copy of ${project?.name}"/>--}%
%{--    </div>--}%

%{--    <div class="modal-footer">--}%
%{--        <button type="button" class="btn btn-secondary" id="btnCancelCloneProject">Cancel</button>--}%
%{--        <g:submitButton class="btn btn-primary" id="btnCopyProject" name="Clone Expedition" />--}%
%{--    </div>--}%
</g:form>

<script>
    $("#expeditionName").select().focus();

    $("#btnCancelCloneProject").click(function (e) {
        e.preventDefault();
        bvp.hideModal();
    });
</script>