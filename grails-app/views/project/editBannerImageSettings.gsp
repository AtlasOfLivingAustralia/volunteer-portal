<%@ page import="au.org.ala.volunteer.Project" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Edit Expedition ${projectInstance.name}"/></title>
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

<g:form name="uploadFeaturedImageForm" action="uploadFeaturedImage" controller="project" method="post" enctype="multipart/form-data">
    <g:hiddenField name="id" value="${projectInstance.id}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_IMAGE}"/>

    <div class="row g-4">
        <div class="col-xl-8">
            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Expedition image</h2>
                <div class="card-body">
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
                    <cl:ifSiteAdmin>
                        <cl:ifProjectHasFeaturedImage project="${projectInstance}">
                            <div>
                                <h3 class="fs-6 fw-bold">Featured Image Metadata</h3>
                                <cl:featuredImageMetaData project="${projectInstance}"/>
                            </div>
                        </cl:ifProjectHasFeaturedImage>
                    </cl:ifSiteAdmin>
                </div>
            </section>
        </div>

        <div class="col-xl-4">
            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Upload image</h2>
                <div class="card-body">
                    <div class="mb-3">
                        <label class="form-label fw-bold" for="featuredImage">Upload Image</label>
                        <input type="file" class="form-control" name="featuredImage" id="featuredImage" accept="image/jpeg,image/png"/>
                        <div class="form-text text-muted">
                            <g:message code="file.upload.allowed.image.types" default="Allowed file types: JPEG, PNG." args="['JPEG, PNG', '512KB (half a MB)']"/>
                        </div>
                        <blockquote class="small">
                            <i class="bi bi-info-lg me-2" aria-hidden="true"></i> For best results and to preserve quality, it is recommend that the expedition image aspect ratio sits anywhere between <strong>3:2</strong> and <strong>4:3</strong> with a minimum of <strong>600px width</strong>.
                        </blockquote>
                    </div>

                    <div>
                        <label class="form-label fw-bold" for="featuredImageCopyright">Image copyright text</label>
                        <g:textField name="featuredImageCopyright" class="form-control" value="${projectInstance.featuredImageCopyright}"/>
                        <cl:ifProjectHasFeaturedImage project="${projectInstance}">
                            <g:if test="${!projectInstance.featuredImageCopyright}">
                                <div class="form-text text-danger">It is highly recommended that you provide image copyright text with your featured image.</div>
                            </g:if>
                        </cl:ifProjectHasFeaturedImage>
                    </div>
                </div>
            </section>
        </div>
    </div>

    <div class="d-flex align-items-center gap-3 mt-4">
        <g:submitButton class="btn btn-primary px-4" name="Update"/>
        <cl:ifProjectHasFeaturedImage project="${projectInstance}">
            <a class="btn btn-outline-danger" id="clearImageSettings" href="${createLink(controller: 'project', action: 'removeFeaturedImage', id: projectInstance.id)}">Remove image</a>
        </cl:ifProjectHasFeaturedImage>
    </div>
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
