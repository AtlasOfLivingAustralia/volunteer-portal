<%@ page import="au.org.ala.volunteer.Project" %>
<!doctype html>
<html>
<head>
    <meta name="layout" content="digivol-projectSettings"/>
</head>

<body>

<content tag="pageTitle">Expedition Image</content>

<content tag="adminButtonBar">
</content>

<div class="mb-3 text-center">
    <div class="thumbnail display-inline-block">
        <cl:featuredImage project="${projectInstance}" class="img-fluid" style="width: 600px;"/>
        <figcaption class="figure-caption my-2">
            <cl:ifProjectHasFeaturedImage project="${projectInstance}">
                <g:message code="image.attribution.prefix" default="Image"/> - ${projectInstance.featuredImageCopyright}
            </cl:ifProjectHasFeaturedImage>
            <cl:ifProjectHasNoFeaturedImage project="${projectInstance}">
                <g:message code="image.placeholder.label" default="Placeholder Image"/>
            </cl:ifProjectHasNoFeaturedImage>
        </figcaption>
    </div>
</div>
<cl:ifProjectHasFeaturedImage project="${projectInstance}">
<div class="mb-3">
    <h5>Featured Image Metadata</h5>
    <cl:featuredImageMetaData project="${projectInstance}"/>
</div>
</cl:ifProjectHasFeaturedImage>

<g:form name="uploadFeaturedImageForm" action="uploadFeaturedImage" controller="project" method="post" enctype="multipart/form-data">

    <g:hiddenField name="id" value="${projectInstance.id}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_IMAGE}" />


    <div class="mb-3">
        <label class="form-label fw-semibold" for="featuredImage">Upload Image</label>
        <input type="file" class="form-control" name="featuredImage" id="featuredImage" accept="image/jpeg,image/png"/>
        <div class="form-text text-muted">
            <g:message code="file.upload.allowed.image.types" default="Allowed file types: JPEG, PNG." args="['JPEG, PNG', '512KB (half a MB)']"/>
        </div>
        <blockquote class="small">
            <i class="bi bi-info-lg me-2" aria-hidden="true"></i> For best results and to preserve quality, it is recommend that the expedition image aspect ratio sits anywhere between <strong>3:2</strong> and <strong>4:3</strong> with a minimum of <strong>600px width</strong>.
        </blockquote>
    </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="featuredImageCopyright">Image copyright text</label>
        <g:textField name="featuredImageCopyright" class="form-control" value="${projectInstance.featuredImageCopyright}"/>
        <cl:ifProjectHasFeaturedImage project="${projectInstance}">
            <g:if test="${!projectInstance.featuredImageCopyright}">
                <div class="form-text text-danger">It is highly recommended that you provide image copyright text with your featured image.</div>
            </g:if>
        </cl:ifProjectHasFeaturedImage>
    </div>

    <content tag="pageFooter">
        <g:submitButton class="btn btn-primary" name="Update" onclick="document.uploadFeaturedImageForm.submit();"/>
        <cl:ifProjectHasFeaturedImage project="${projectInstance}">
            <a class="btn btn-outline-danger ms-2" id="clearImageSettings" href="${createLink(controller: 'project', action: 'removeFeaturedImage', id: projectInstance.id)}">Remove image</a>
        </cl:ifProjectHasFeaturedImage>
    </content>

</g:form>

<asset:script type='text/javascript'>
    $(function () {

        $('#clearImageSettings').on('click', function (e) {
            e.preventDefault();
            let self = this;
            bvp.confirm('The featured image and attribution text will be deleted. Are you sure?', function () {
                window.location.href = $(self).attr('href');
            });
        });
    });
</asset:script>

</body>
</html>
