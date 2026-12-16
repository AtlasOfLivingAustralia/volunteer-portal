<%@ page import="au.org.ala.volunteer.AggregationType; au.org.ala.volunteer.AchievementType; au.org.ala.volunteer.AchievementDescription" %>
<div class="mb-3 form-group required">
    <label class="form-label fw-semibold" for="name">
        <g:message code="achievementDescription.name.label" default="Name"/>
    </label>
    <g:textField class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'name', 'is-invalid')}" name="name" required="required" value="${achievementDescriptionInstance?.name}"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="name"/>
</div>

<div class="mb-3 form-group required">
    <label class="form-label fw-semibold" for="description">
        <g:message code="achievementDescription.description.label" default="Description"/>
    </label>
    <g:textArea class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'description', 'is-invalid')}" rows="5" name="description" required="required"
                value="${achievementDescriptionInstance?.description}"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="description"/>
</div>

<div class="mb-3 form-group required">
    <label class="form-label fw-semibold" for="type">
        <g:message code="achievementDescription.type.label" default="Type"/>
    </label>
    <g:select name="type" class="form-select ${(achievementDescriptionInstance?.errors?.hasFieldErrors('type') || achievementDescriptionInstance?.errors?.hasFieldErrors('aggregationType')) ? 'is-invalid' : ''}" from="${AchievementType?.values()}" keys="${AchievementType.values()*.name()}" required="required"
              value="${achievementDescriptionInstance?.type?.name()}"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="type"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="aggregationType"/>
</div>

<div class="mb-3 esType">
    <label class="form-label fw-semibold" for="searchQuery">
        <g:message code="achievementDescription.searchQuery.label" default="Search Query"/>
    </label>
        <g:textArea class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'searchQuery', 'is-invalid')}" rows="10" name="searchQuery"
                    value="${achievementDescriptionInstance?.searchQuery}"/>
        <cl:fieldError bean="${achievementDescriptionInstance}" field="searchQuery"/>
</div>

<div class="mb-3 esType">
    <label class="form-label fw-semibold" for="count">
        <g:message code="achievementDescription.count.label" default="Count"/>
    </label>
    <g:field class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'count', 'is-invalid')}" name="count" type="number" min="0"
             value="${achievementDescriptionInstance?.count}"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="count"/>
</div>

<div class="mb-3 agType">
    <label class="form-label fw-semibold" for="aggregationQuery">
        <g:message code="achievementDescription.aggregationQuery.label" default="Aggregation Query"/>
    </label>
    <g:textArea class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'aggregationQuery', 'is-invalid')}" rows="10" name="aggregationQuery"
                value="${achievementDescriptionInstance?.aggregationQuery}"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="aggregationQuery"/>
</div>

<div class="mb-3 grType">
    <label class="form-label fw-semibold" for="code">
        <g:message code="achievementDescription.badge.label" default="Code"/>
    </label>
    <g:textArea class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'code', 'is-invalid')}" rows="10" name="code" value="${achievementDescriptionInstance?.code}"/>
    <cl:fieldError bean="${achievementDescriptionInstance}" field="code"/>
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="file-select">
        <g:message code="achievementDescription.badge.label" default="Badge image"/>
    </label>
    <g:hiddenField name="badge" value="${achievementDescriptionInstance?.badge}"/>
    <cl:ifAchievementHasBadge achievementDescription="${achievementDescriptionInstance}">
        <div class="thumbnail-admin-row">
            <img id="badge-image" class="admin-badge-display img-fluid img-thumbnail"
                 src="<cl:achievementBadgeUrl achievement="${achievementDescriptionInstance}"/>"
                 style="max-width: 140px;"
                 alt="Achievment Badge Image"/>
        </div>
        <div class="input-group mt-2">
            <input type="file" class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'badge', 'is-invalid')}" id="file-select" accept="image/jpeg,image/png"/>
            <button type="button" id="upload-button" class="btn btn-secondary">Replace Image</button>
            <cl:fieldError bean="${achievementDescriptionInstance}" field="badge"/>
        </div>
    </cl:ifAchievementHasBadge>
    <cl:ifAchievementHasNoBadge achievementDescription="${achievementDescriptionInstance}">
        <div id="upload-badge-image" class="thumbnail-admin-row d-none">
            <img id="badge-image" class="admin-badge-display img-fluid img-thumbnail"
                 src="https://via.placeholder.com/140x140/a6cade/2B779A.png?text=Achievement+Badge"
                 style="max-width: 140px;"
                 alt="Achievment Badge Image"/>
        </div>
        <div class="input-group mt-2">
            <input type="file" class="form-control ${hasErrors(bean: achievementDescriptionInstance, field: 'badge', 'is-invalid')}" id="file-select" accept="image/jpeg,image/png"/>
            <button type="button" id="upload-button" class="btn btn-secondary">Upload</button>
            <cl:fieldError bean="${achievementDescriptionInstance}" field="badge"/>
        </div>
        <div class="form-text text-muted">
            Upload a badge before submitting the form.
        </div>
    </cl:ifAchievementHasNoBadge>
</div>

<div id="upload-progress" class="fieldcontain d-none" role="status" aria-live="polite" aria-atomic="true" aria-label="Badge image upload status">
    <div class="progress">
        <div class="progress-bar progress-bar-striped progress-bar-animated" role="progressbar"
             style="width: 0%;" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"
             aria-label="Image upload progress"></div>
    </div>
</div>

<div id="upload-status-message" class="visually-hidden" role="status" aria-live="polite" aria-atomic="true"></div>

<asset:script type="text/javascript">
jQuery(function($) {
    const id = "${achievementDescriptionInstance?.id ?: 0}";
    const badgeBase = "${cl.achievementBadgeBase()}";
    const noBadgeUrl = "https://via.placeholder.com/140x140/a6cade/2B779A.png?text=Achievement+Badge";

    function toggleTypeFields() {
        const type = $('#type').val();
        switch (type) {
            case "ELASTIC_SEARCH_QUERY":
                toggleEsFields(true);
                toggleGroovyFields(false);
                toggleEsAgFields(false);
                break;
            case "GROOVY_SCRIPT":
                toggleEsFields(false);
                toggleGroovyFields(true);
                toggleEsAgFields(false);
                break;
            case "ELASTIC_SEARCH_AGGREGATION_QUERY":
                toggleEsFields(true);
                toggleEsAgFields(true);
                toggleGroovyFields(true);
                break;
        }
    }

    function toggleEsFields(on) { toggleFields('.esType', on) }
    function toggleEsAgFields(on) { toggleFields('.agType', on) }
    function toggleGroovyFields(on) { toggleFields('.grType', on) }

    function toggleFields(selector, on) {
        // The asterisk comes from .form-group.required in modules/_forms.scss - one mechanism, no indicator span.
        const $group = $(selector);
        $group.toggleClass('required', on).toggleClass('d-none', !on);
        $group.find('input,textarea,select').attr('aria-required', on ? 'true' : null);
    }

    const searchEditor = CodeMirror.fromTextArea(document.getElementById("searchQuery"), {
        matchBrackets: true,
        autoCloseBrackets: true,
        mode: "application/json",
        lineWrapping: true,
        theme: 'monokai'
    });
    const aggEditor = CodeMirror.fromTextArea(document.getElementById("aggregationQuery"), {
        matchBrackets: true,
        autoCloseBrackets: true,
        mode: "application/json",
        lineWrapping: true,
        theme: 'monokai'
    });
    const codeEditor = CodeMirror.fromTextArea(document.getElementById("code"), {
        matchBrackets: true,
        autoCloseBrackets: true,
        mode: "text/x-groovy",
        lineWrapping: true,
        theme: 'monokai'
    });

    function updateTextArea(editor, event) {
        const ta = editor.getTextArea();
        const val = editor.getValue();
        ta.value = val;
        //editor.getTextArea().value = editor.getValue()
    }

    searchEditor.on('change', updateTextArea);
    aggEditor.on('change', updateTextArea);
    codeEditor.on('change', updateTextArea);

    toggleTypeFields();
    $('#type').change(function(e) { toggleTypeFields(); });

    const $uploadProgress = $('#upload-progress');
    const $uploadStatusMessage = $('#upload-status-message');

    function announceUploadStatus(message) {
        $uploadStatusMessage.text(message);
    }

    function upload(event) {
        event.preventDefault();
        // Get the selected files from the input.
        const files = $('#file-select').prop('files');
        // Create a new FormData object.
        const formData = new FormData();
        // Loop through each of the selected files.
        if (files.length === 0) return;

        const file = files[0];

        // Check the file type.
        if (!file.type.match('image.*')) {
            alert("File type " + file.type + "doesn't match image.*");
            return;
        }

        if (id !== "0") formData.append('id', id);

        // Add the file to the request.
        formData.append('imagefile', file, file.name);
        const r = $.ajax({
            type: 'POST',
            headers: {
                Accept : "application/json"
            },
            url: '${createLink(controller: 'achievementDescription', action: 'uploadBadgeImage')}?format=json',
            data: formData,
            processData: false,
            contentType: false,
            xhr: uploadProgressXhrFactory
        });

        event.target.innerHTML = 'Uploading...';
        announceUploadStatus('Uploading badge image.');

        r.done(function( data, textStatus, jqXHR ) {
            $uploadProgress.addClass('d-none');
            announceUploadStatus('Badge image upload complete.');
            $('#badge').val(data.filename).trigger('change');
            event.target.innerHTML = 'Upload';
        });

        r.fail(function ( jqXHR, textStatus, errorThrown ) {
            $uploadProgress.addClass('d-none');
            const message = jqXHR.responseJSON && jqXHR.responseJSON.error
                ? jqXHR.responseJSON.error : 'Upload failed. Please try again.';
            announceUploadStatus(message);
            bvp.alert(bvp.htmlEscape(message));
            event.target.innerHTML = 'Upload';
            console.log(errorThrown);
        });
    }

    function uploadProgressXhrFactory() {
        const xhr = new window.XMLHttpRequest();
        //Upload progress
        xhr.upload.addEventListener("progress", function(evt){
            if (evt.lengthComputable) {
                const percentComplete = evt.loaded / evt.total;
                $uploadProgress.removeClass('d-none');
                $('#upload-progress .progress-bar')
                    .width(percentComplete*100+"%")
                    .attr('aria-valuenow', Math.round(percentComplete*100));
            }
        }, false);
        return xhr;
    }

    $('#upload-button').click(upload);

    $('#badge').change(function (e) {
        const i = $(e.target).val();
        const src = i ? badgeBase + i : noBadgeUrl;
        $('#badge-image').attr('src',src);
        $('#upload-badge-image').removeClass('d-none');
    });

});
</asset:script>