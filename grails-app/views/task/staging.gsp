<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Stage Tasks ${projectInstance.name}"/></title>
</head>

<body>

<cl:adminHeaderContent title="Edit Expedition" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage Expeditions')],
                [link: createLink(controller: 'project', action: 'index', id: projectInstance.id), label: projectInstance.name]
        ]
    %>
    <g:render template="/project/settingsHeader" model="[projectInstance: projectInstance]"/>
</cl:adminHeaderContent>

<cl:globalErrors bean="${projectInstance}"/>

<div class="row g-3 mb-4">
    <div class="col-xl-8">
        <section class="card shadow-sm h-100">
            <h2 class="card-header bg-body-tertiary d-flex align-items-center justify-content-between fs-6 mb-0">
                <span class="fw-semibold"><i class="bi bi-images me-1 text-primary" aria-hidden="true"></i>Staging &amp; data configuration</span>
                <span class="text-body-secondary small">Steps 1–3</span>
            </h2>
            <div class="card-body d-flex flex-column gap-3">
                <div class="d-flex flex-wrap align-items-center justify-content-between gap-3 pb-3 border-bottom">
                    <div class="flex-grow-1">
                        <div class="fw-semibold"><span class="badge rounded-pill text-bg-primary me-1">1</span>Upload task files</div>
                        <div class="text-body-secondary small mt-1">
                            Upload your <g:if test="${isAudioProject}">audio samples</g:if><g:else>images</g:else> to the staging area.
                            <g:if test="${!isAudioProject}">
                                You can also upload auxiliary text files (e.g. OCR text) to attach data to individual tasks.
                                <cl:helpText markdown="${false}" placement="left" customClass="upload-images-tooltip">
                                    <p>
                                        Image filenames should be of the form <code>&lt;filename&gt;.jpg</code>
                                        <br/>Example: image01.jpg
                                    </p>
                                    <p>Text files must match the following pattern:</p>
                                    <code>&lt;imageFilename&gt;__&lt;DwC field name&gt;__&lt;record index&gt;.txt</code>
                                    where:
                                    <ul>
                                        <li><code>imageFilename</code> matches exactly the name of an image file already uploaded, including its extension</li>
                                        <li><code>DwC field name</code> is the name of the field populated with the file contents</li>
                                        <li><code>record index</code> is the index when a field can contain multiple values (defaults to 0)</li>
                                    </ul>
                                    <p><strong>Important:</strong> <code>__</code> in the filename means two underscore characters.</p>
                                    <p>For example, <code>image01.jpg__occurrenceRemarks__0.txt</code> populates <em>occurrenceRemarks</em> for image01.jpg.</p>
                                </cl:helpText>
                            </g:if>
                            <g:else>
                                Note: AAC files will be renamed to *.mp3 due to file format requirements.
                            </g:else>
                        </div>
                    </div>
                    <button type="button" id="btnSelectImages" class="btn btn-outline-primary btn-sm flex-shrink-0">
                        <i class="bi bi-folder2-open me-1" aria-hidden="true"></i>Select files
                    </button>
                </div>

                <div id="upload-progress"></div>

                <div class="row g-3 align-items-center">
                    <div class="col-lg-7">
                        <div class="d-flex flex-column align-items-start gap-2">
                            <div>
                                <div class="fw-semibold small">
                                    <span class="badge rounded-pill text-bg-secondary me-1">2</span>
                                    Upload data file
                                    <span class="badge text-bg-light border text-body-secondary ms-1">Optional</span>
                                </div>
                                <div class="text-body-secondary small">CSV file with extra task data or template field values.</div>
                            </div>
                            <g:if test="${hasDataFile}">
                                <div class="btn-group btn-group-sm" role="group" aria-label="Data file actions">
                                    <a class="btn btn-outline-secondary" href="${dataFileUrl}" target="_blank">
                                        <i class="bi bi-eye me-1" aria-hidden="true"></i>View data file
                                    </a>
                                    <button type="button" class="btn btn-outline-danger" id="btnClearDataFile">
                                        <i class="bi bi-x-lg me-1" aria-hidden="true"></i>Clear
                                    </button>
                                </div>
                            </g:if>
                            <g:else>
                                <button type="button" class="btn btn-outline-secondary btn-sm flex-shrink-0"
                                        id="btnUploadDataFile"
                                        <g:if test="${isAudioProject}">disabled="disabled" title="Not applicable for audio expeditions"</g:if>>
                                    <i class="bi bi-upload me-1" aria-hidden="true"></i>Upload data file
                                </button>
                            </g:else>
                        </div>
                    </div>

                    <div class="col-lg-5">
                        <div class="d-flex flex-column align-items-start gap-2">
                            <div>
                                <div class="fw-semibold small">
                                    <span class="badge rounded-pill text-bg-secondary me-1">3</span>
                                    Configure columns
                                    <span class="badge text-bg-light border text-body-secondary ms-1">Optional</span>
                                </div>
                                <div class="text-body-secondary small">
                                    Pre-populate fields in your template.
                                    <cl:helpText>
                                        <p>Pre-populated field values can be derived from the image filename, or portions thereof, or read from a CSV data file keyed by the image filename.</p>
                                        <p><strong>Note:</strong> Only data displayed in the staged images table will be loaded.</p>
                                    </cl:helpText>
                                </div>
                            </div>
                            <button type="button" class="btnAddFieldDefinition btn btn-outline-secondary btn-sm flex-shrink-0"
                                    <g:if test="${isAudioProject}">disabled="disabled" title="Not applicable for audio expeditions"</g:if>>
                                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>Add column
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </div>

    <div class="col-xl-4">
        <section class="card shadow-sm h-100 border-primary-subtle">
            <h2 class="card-header bg-body-tertiary d-flex align-items-center justify-content-between fs-6 mb-0">
                <span class="fw-semibold"><span class="badge rounded-pill text-bg-primary me-1">4</span>Create tasks</span>
            </h2>
            <div class="card-body d-flex flex-column justify-content-between gap-3">
                <p class="text-body-secondary small mb-0">
                    Review the staged <g:if test="${isAudioProject}">audio samples</g:if><g:else>images</g:else> and mapped values below, then create tasks from the staged set.
                </p>
                <button type="button" id="btnLoadTasks" class="btn btn-primary w-100">
                    <i class="bi bi-check2-circle me-1" aria-hidden="true"></i>
                    Create tasks from staged <g:if test="${isAudioProject}">audio</g:if><g:else>images</g:else>
                </button>
            </div>
        </section>
    </div>
</div>

<div id="stagedImages">
    <g:include controller="task" action="stagedImages"/>
</div>
<script id="upload-progress-tmpl" type="text/x-handlebars">
<div id="upload-progress">
<div class="row">
  <div class="col-sm-6">
    <p>
      <span>Files uploaded: {{complete}}</span>
      {{#errors}}<span>Files failed: {{errors}}</span>{{/errors}}
      <span>Files remaining: {{remaining}}</span>
      <span>Total files: {{total}}</span>
      <button id="pause-upload" class="btn btn-sm btn-outline-secondary{{#paused}} active{{/paused}}">{{^paused}}Pause{{/paused}}{{#paused}}Resume{{/paused}}</button>
      <button id="cancel-upload" class="btn btn-sm btn-secondary">Cancel</button>
    </p>
  </div>
  <div class="col-sm-6">
  {{#currentFiles}}
    <div data-key="{{filename}}">
      <p>{{filename}} uploading</p>
      <div class="progress">
        <div class="progress-bar" role="progressbar" aria-valuenow="{{progress}}" aria-valuemin="0" aria-valuemax="100"><span class="visually-hidden">{{progress}}%</span></div>
      </div>
    </div>
  {{/currentFiles}}
  </div>
  <div class="col-sm-12">
    <div class="progress">
      <div class="progress-bar{{#remaining}} progress-bar-striped active{{/remaining}}" role="progressbar" aria-valuenow="{{progress}}" aria-valuemin="0" aria-valuemax="100" style="width: {{progress}}%"><span class="visually-hidden">{{progress}}%</span></div>
    </div>
  </div>
</div>

</div>
</script>
<asset:javascript src="digivol-stageImage.js" asset-defer="" />
<asset:script type='text/javascript'>

    digivolStageFiles({
        projectId: ${projectInstance.id},
        isAudioProject: ${isAudioProject},
        stagedImagesUrl: "${createLink(action: 'stagedImages', params: [projectId: projectInstance.id])}",
        uploadFileUrl: "${createLink(controller: 'ajax', action: 'resumableUploadImage', params: [projectId: projectInstance.id])}",
        uploadAudioUrl: "${createLink(controller: 'ajax', action: 'resumableUploadAudio', params: [projectId: projectInstance.id])}",
        unStageImageUrl: "${createLink(controller: 'task', action: 'unstageImage', params: [projectId: projectInstance.id])}&imageName=",
        addFieldUrl: "${createLink(action: 'editStagingFieldFragment', params: [projectId: projectInstance.id])}",
        clearStagingUrl: "${createLink(controller: 'task', action: 'deleteAllStagedImages', params: [projectId: projectInstance.id])}",
        exportCSVUrl: "${createLink(controller: "task", action: 'exportStagedTasksCSV', params: [projectId: projectInstance.id])}",
        editFieldUrl: "${createLink(action: 'editStagingFieldFragment', params: [projectId: projectInstance.id])}&fieldDefinitionId=",
        deleteFieldUrl:"${createLink(controller: 'task', action: 'deleteFieldDefinition', params: [projectId: projectInstance.id])}&fieldDefinitionId="
    }, window);

    $(document).ready(function () {

        bvp.bindTooltips(".fieldHelp");

        $(".btnAddFieldDefinition").click(function(e) {
            e.preventDefault();
            var options = {
                title: "Add field definition",
                url: "${createLink(action: 'editStagingFieldFragment', params: [projectId: projectInstance.id])}"
            };
            bvp.showModal(options);
        });

        $("#btnLoadTasks").click(function(e) {
            e.preventDefault();
            window.location = "${createLink(controller: 'task', action: 'loadStagedTasks', params: [projectId: projectInstance.id])}";
        });

        $("#btnUploadDataFile").click(function(e) {
            e.preventDefault();
            var options = {
                title: "Upload a data file",
                url:"${createLink(action: 'uploadDataFileFragment', params: [projectId: projectInstance.id])}"
            };
            bvp.showModal(options);

        });

        $("#btnCancelDataFileUpload").click(function (e) {
            e.preventDefault();
            bvp.hideModal();
        });

        $("#btnClearDataFile").click(function(e) {
            e.preventDefault();
            window.location = "${createLink(controller: 'task', action: 'clearStagedDataFile', params: [projectId: projectInstance.id])}";
        });

    });

</asset:script>
</body>
</html>
