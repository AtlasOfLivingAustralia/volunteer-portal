<div>

    <g:uploadForm action="uploadInstitutionImage">
        <g:hiddenField name="id" value="${institutionInstance.id}"/>
        <g:hiddenField name="imageType" value="${imageType ?: 'main'}"/>
        <div class="mb-3">
            <label class="form-label fw-semibold" for="imagefile">Image file</label>
            <div class="input-group">
                <input type="file" class="form-control" id="imagefile" name="imagefile" accept="image/jpeg,image/png" aria-describedby="institutionImageHelp"/>
                <g:submitButton name="btnUploadInstitutionImage" class="btn btn-primary" value="Upload"/>
            </div>
            <div class="form-text" id="institutionImageHelp">Choose a JPEG or PNG image.</div>
        </div>
        <div class="mb-3">
            <button type="button" class="btn btn-secondary float-end" id="btnCancelInstitutionImageUpload">Cancel</button>
        </div>
    </g:uploadForm>

</div>
<script>

    $("#btnCancelInstitutionImageUpload").click(function (e) {
        e.preventDefault();
        bvp.hideModal();
    });


</script>