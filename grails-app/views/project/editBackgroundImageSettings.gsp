<%@ page import="au.org.ala.volunteer.Project" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Edit Expedition ${projectInstance.name}"/></title>
    <asset:stylesheet src="bootstrap-colorpicker"/>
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

<g:form action="uploadBackgroundImage" name="uploadBackgroundImageForm" controller="project" method="post" enctype="multipart/form-data">
    <g:hiddenField name="id" value="${projectInstance.id}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_BG_IMAGE}"/>

    <div class="row g-4">
        <div class="col-xl-8">
            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Background image</h2>
                <div class="card-body">
                    <cl:hasProjectBackgroundImage project="${projectInstance}">
                        <div class="text-center">
                            <div class="thumbnail display-inline-block">
                                <cl:backgroundImage project="${projectInstance}" class="img-fluid" style="width: 600px;"/>
                            </div>
                        </div>
                    </cl:hasProjectBackgroundImage>
                    <cl:hasNoProjectBackgroundImage project="${projectInstance}">
                        <div class="alert alert-info mb-0">No background image uploaded.</div>
                    </cl:hasNoProjectBackgroundImage>
                </div>
            </section>
        </div>

        <div class="col-xl-4">
            <section class="card shadow-sm">
                <h2 class="card-header bg-light fs-6 fw-bold mb-0">Upload image</h2>
                <div class="card-body">
                    <div class="mb-3">
                        <label class="form-label fw-bold" for="backgroundImage">Background Image</label>
                        <input type="file" class="form-control" name="backgroundImage" id="backgroundImage" accept="image/jpeg,image/png"/>
                        <div class="form-text text-muted">
                            <g:message code="file.upload.allowed.image.types" default="Allowed file types: JPEG, PNG." args="['JPEG, PNG', '1MB']"/>
                        </div>
                        <blockquote class="small">
                            <i class="bi bi-info-lg me-2" aria-hidden="true"></i> For best results and to preserve quality, it is recommended
                            that the background image has a <strong>resolution</strong> of at least <strong>2 megapixels</strong> (eg: 1920 x 1080).
                            <br/>
                            <strong class="ms-4">The darker the image the better!</strong>
                        </blockquote>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-bold" for="backgroundImageAttribution">Image attribution text</label>
                        <g:textField name="backgroundImageAttribution" class="form-control" value="${projectInstance.backgroundImageAttribution}"/>
                        <cl:hasProjectBackgroundImage project="${projectInstance}">
                            <g:if test="${!projectInstance.backgroundImageAttribution}">
                                <div class="form-text text-danger">It is highly recommended that you provide image attribution text with your background image.</div>
                            </g:if>
                        </cl:hasProjectBackgroundImage>
                    </div>

                    <div>
                        <label class="form-label fw-bold" for="backgroundImageOverlayColour">Background image overlay colour (rgba)
                            <cl:helpText>This will be applied over the background image.  Use this if the background image makes the text that overlays it unreadable.  A good starting point is black at half opacity (i.e. `rgba(0,0,0,0.5)`).</cl:helpText>
                        </label>
                        <div class="input-group colpick" data-format="rgba">
                            <g:textField name="backgroundImageOverlayColour" class="form-control" value="${projectInstance?.backgroundImageOverlayColour}"/>
                            <span class="input-group-text"><i></i></span>
                        </div>

                        <button role="button" type="button" id="setDefaultOverlay" class="btn btn-secondary btn-sm mt-2">Set to default</button>
                    </div>
                </div>
            </section>
        </div>
    </div>

    <div class="d-flex align-items-center gap-3 mt-4">
        <g:submitButton class="btn btn-primary px-4" name="Update"/>
        <cl:hasProjectBackgroundImage project="${projectInstance}">
            <a class="btn btn-outline-danger" id="clearImageSettings" href="${createLink(action: 'clearBackgroundImageSettings', id: projectInstance.id)}">Remove image</a>
        </cl:hasProjectBackgroundImage>
    </div>
</g:form>

<asset:javascript src="bootstrap-colorpicker" asset-defer=""/>
<asset:script type='text/javascript'>
    $(function () {

        $('#clearImageSettings').on('click', function (e) {
            e.preventDefault();
            let self = this;
            bvp.confirm('The background image and attribution text will be deleted. Are you sure?', function () {
                window.location.href = $(self).attr('href');
            });
        });

        $('.colpick').colorpicker({component: '.input-group-text'});
        $('#setDefaultOverlay').click(function () {
            $('#backgroundImageOverlayColour').parent('.colpick').colorpicker('setValue', 'rgba(0,0,0,0.5)');
        });

        bvp.bindTooltips();
    });
</asset:script>

</body>
</html>
