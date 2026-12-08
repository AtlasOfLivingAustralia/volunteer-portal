<div class="alert alert-danger" id="dialogMessageDiv" style="display: none">
</div>

<div class="mb-3">
    <label class="form-label fw-semibold" for="newCollectionCode">Collection code:</label>
    <g:textField name="newCollectionCode" class="form-control"/>
</div>

<div class="mb-3">
    <button type="button" class="btn btn-secondary" id="btnCancelCreateCollectionCode">Cancel</button>
    <button type="button" class="btn btn-primary" id="btnCreateNewCollectionCode">Create</button>
</div>

<script>
    $("#btnCancelCreateCollectionCode").click(function (e) {
        e.preventDefault();
        bvp.hideModal();
    });

    $("#btnCreateNewCollectionCode").click(function (e) {
        e.preventDefault();
        var code = $("#newCollectionCode").val();
        if (code) {
            $.ajax("${createLink(action:'ajaxCreateNewCollectionCode')}?code=" + code).done(function (result) {
                if (result.success) {
                    bvp.newCollectionCode = code;
                    bvp.hideModal();
                } else {
                    $("#dialogMessageDiv").html(result.message).css("display", "block");
                }
            });
        }
    });
</script>