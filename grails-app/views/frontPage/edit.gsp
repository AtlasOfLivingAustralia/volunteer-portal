<%@ page import="au.org.ala.volunteer.Project" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <title><g:message code="frontPage.label" default="Front Page Configuration"/></title>
    <g:set var="entityName" value="${message(code: 'frontPage.label', default: 'Front Page')}"/>
</head>

<body class="admin">

<g:hasErrors bean="${frontPage}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: frontPage, style: 'danger',
                      alertTitle: message(code: 'default.not.updated.message', default: 'Front Page could not be updated', args: [entityName, '']),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Front Page. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>


<div class="container">
    <cl:headerContent title="${message(code: 'default.frontpageoptions.label', default: 'Front Page Options')}" selectedNavItem="bvpadmin">
        <%
            pageScope.crumbs = [
                    [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
            ]
        %>
    </cl:headerContent>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">${entityName} Details</h4>
            <p class="card-subtitle text-muted small mb-0">
                Edit the following details for your ${entityName}.
            </p>
        </div>

        <g:form action="save">
        <div class="card-body">
            <div class="mb-3">
                <label for="systemMessage" class="form-label fw-semibold"><g:message code="frontPage.systemMessage.label" default="System message"/></label>
                    <g:textArea class="form-control ${hasErrors(bean: frontPage, field: 'systemMessage', 'is-invalid')}" maxlength="255" rows="4" name="systemMessage" value="${frontPage?.systemMessage}"/>
                    <cl:fieldError bean="${frontPage}" field="systemMessage"/>
                    <div class="char-counter">
                        <web:badge badge="default" class="float-end count_message" id="count_message">x</web:badge>
                    </div>
                    <span class="form-text">(Displayed on every page)</span>
            </div>

            <div class="form-check mb-3">
                <g:checkBox name="randomProjectOfTheDay" class="form-check-input" id="randomProjectToggle" value="${frontPage.randomProjectOfTheDay}" />
                <label for="randomProjectOfTheDay" class="form-label fw-semibold">
                    <g:message code="frontPage.randomProjectOfTheDay.label" default="Select a random Expedition for the day" />
                </label>
            </div>

            <div class="mb-3">
                <label for="projectOfTheDay" class="form-label fw-semibold"><g:message code="frontPage.projectOfTheDay.label" default="Expedition of the day"/></label>
                    <select name="projectOfTheDay" id="projectOfTheDay" class="form-select">
                        <option value="">- Select an Expedition -</option>
                        <cl:projectSelectGrouped archiveFlag="${false}" inactiveFlag="${false}"
                                                 selectedProject="${frontPage.projectOfTheDay?.id}" />
                    </select>
            </div>

            <div class="mb-3">
                <g:link class="btn btn-sm btn-outline-secondary" action="edit" controller="project"
                        id="${frontPage.projectOfTheDay?.id}">Edit&nbsp;selected expedition</g:link>

                <button class="btn btn-sm btn-outline-secondary" id="btnFindProject">Find an expedition</button>
            </div>

            <div class="mb-3 form-check">
                <g:checkBox name="showAchievements" class="form-check-input ${hasErrors(bean: frontPage, field: 'showAchievements', 'is-invalid')}" value="${frontPage.showAchievements}"/>
                <label for="useGlobalNewsItem" class="form-label fw-semibold"><g:message code="frontPage.showAchievements.label"
                                                                                          default="Show achievements on User stats page"/></label>
                <cl:fieldError bean="${frontPage}" field="showAchievements"/>
            </div>

            <div class="form-check mb-3">
                <g:checkBox name="enableTaskComments" class="form-check-input ${hasErrors(bean: frontPage, field: 'enableTaskComments', 'is-invalid')}" value="${frontPage.enableTaskComments}"/>
                <label for="enableTaskComments" class="form-label fw-semibold col-md-9"><g:message code="frontPage.enableTaskComments.label"
                                                                                       default="Enable task commenting"/></label>
                <cl:fieldError bean="${frontPage}" field="enableTaskComments"/>
            </div>

            <div class="form-check mb-3">
                <g:checkBox name="enableForum" class="form-check-input ${hasErrors(bean: frontPage, field: 'enableForum', 'is-invalid')}" value="${frontPage.enableForum}"/>
                <label for="enableForum" class="form-label fw-semibold col-md-9"><g:message code="frontPage.enableForum.label"
                                                                                    default="Enable the ${message(code: "default.application.name")} Forum"/></label>
                <cl:fieldError bean="${frontPage}" field="enableForum"/>
            </div>

            <div class="mb-3">
                <label for="numberOfContributors" class="form-label fw-semibold"><g:message code="frontPage.numberOfContributors.label"
                                                                                   default="The number of contributions to show on the front page"/></label>
                <g:field name="numberOfContributors" type="number" min="0" max="10" class="form-control ${hasErrors(bean: frontPage, field: 'numberOfContributors', 'is-invalid')}" value="${frontPage.numberOfContributors}"/>
                <cl:fieldError bean="${frontPage}" field="numberOfContributors"/>
                <div class="form-text">Enter a number between 0 and 10.</div>
            </div>

            <div class="mb-3">
                <label for="heroImageAttribution" class="form-label fw-semibold">
                    <g:message code="frontPage.heroImageAttribution" default="Hero Image Attribution Text" />
                </label>
                <g:field name="heroImageAttribution" type="text" maxlength="255" class="form-control ${hasErrors(bean: frontPage, field: 'heroImageAttribution', 'is-invalid')}" value="${frontPage.heroImageAttribution}" />
                <cl:fieldError bean="${frontPage}" field="heroImageAttribution"/>
                <div class="char-counter">
                    <web:badge badge="default" class="float-end count_message" id="hero_count_message">x</web:badge>
                </div>
            </div>
        </div>
        <div class="card-footer bg-light d-flex justify-content-start py-3">
            <g:submitButton name="save" class="save btn btn-primary" value="${message(code: 'default.button.save.label', default: 'Save Front Page')}"/>
        </div>
        </g:form>
    </div>

    <div class="card shadow mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Hero Image</h4>
            <p class="card-subtitle text-muted small mb-0">
                Upload an optional hero image to be displayed on the front page. The recommended size is 1920px x 1080px. The image will be cropped to fit the screen size of the user.
            </p>
        </div>
        <g:uploadForm id="hero-image-form" controller="frontPage" action="uploadHeroImage" method="post">
            <div class="card-body">
                <div class="row">
                    <div class="col-12 hero-image">
                        <div class="mb-3 text-center">
                            <g:if test="${frontPage.heroImage}">
                                <img class="img-thumbnail img-fluid mb-2" style="max-width: 600px;"
                                     src="${grailsApplication.config.getProperty('server.url', String)}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/hero/${frontPage.heroImage}" alt="Hero Image"/>
                            </g:if>
                        </div>
                        <div class="mb-3">
                            <label for="heroImage" class="form-label fw-semibold">
                                <g:message code="frontPage.heroImage.label" default="Hero Image" />
                            </label>
                            <input id="heroImage" class="form-control" name="heroImage" type="file" accept="image/jpeg,image/png"/>
                        </div>
                    </div>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start py-3">
                <g:submitButton name="save-hero" class="save-hero btn btn-secondary"
                                value="${message(code: 'default.button.save.label', default: 'Save Hero Image')}"/>
                <g:if test="${frontPage.heroImage}">
                    <g:submitButton name="clear-hero" class="clear-hero btn btn-outline-danger ms-1"
                                    value="${message(code: 'frontpage.edit.heroimage.reset.label', default: 'Remove Image')}"/>
                </g:if>
            </div>
        </g:uploadForm>
    </div>

    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white py-3">
            <h4 class="card-title mb-1 fw-bold text-dark">Institutions using Digivol Logos</h4>
            <p class="card-subtitle text-muted small mb-0">
                Upload logos for institutions that are using Digivol. These logos will be displayed on the front page of the site. The recommended size is 200px x 200px. The image will be cropped to fit the screen size of the user.
            </p>
        </div>
        <g:uploadForm controller="frontPage" action="addLogoImage">
            <div class="card-body">
                <h4 class="mb-2">Uploaded Logos</h4>
                <div class="row row-cols-2 row-cols-sm-3 row-cols-md-4 row-cols-lg-5 g-3 mb-5" id="logos">
                </div>
                <div class="border border-bottom mb-3"></div>
                <div class="row">
                    <div class="mb-3">
                        <label for="logoImage" class="form-label fw-semibold">Upload Logo</label>
                        <div class="logos">
                            <input id="uploadLogo" class="form-control" name="uploadLogo" type="file" multiple accept="image/jpeg,image/png"/>
                        </div>
                    </div>
                </div>
            </div>
            <div class="card-footer bg-light d-flex justify-content-start py-3">
                <g:submitButton name="Save Logo" class="btn btn-secondary"/>
            </div>
        </g:uploadForm>
    </div>
</div>
<script id="logo-item" type="x-tmpl-mustache">
<!-- Logo Card Item -->
<div class="col">
  <div class="card h-100 border-light-subtle shadow-sm position-relative logo-card">

    <!-- Top-Right Delete Button -->
    <button type="button"
            class="btn btn-sm btn-outline-danger position-absolute top-0 end-0 m-2 rounded-circle d-flex align-items-center justify-content-center"
            style="width: 28px; height: 28px;"
            title="Remove logo"
            aria-label="Remove logo">
      <i class="fa fa-times"></i>
    </button>

    <!-- Centered Logo Container -->
    <div class="card-body d-flex align-items-center justify-content-center p-4" style="min-height: 140px;">
      <img src="${grailsApplication.config.getProperty('server.url', String)}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/logos/{{src}}"
           alt="${grailsApplication.config.getProperty('server.url')}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/logos/{{src}}"
           class="img-fluid"
           style="max-height: 80px; object-fit: contain;">
    </div>

  </div>
</div>

</script>

<asset:javascript src="frontpage-edit.js" asset-defer=""/>

<asset:script type="text/javascript">

    $(document).ready(function () {

        function initForm() {
            if ($('#randomProjectToggle').is(":checked")) {
                $('#projectOfTheDay').prop('disabled', true);
                $('#projectOfTheDay').removeAttr('required');
            } else {
                $('#projectOfTheDay').attr('required', 'required');
            }
        }
        initForm();

        $('#randomProjectToggle').change(function() {
            if (this.checked) {
                $('#projectOfTheDay').prop('disabled', true);
                $('#projectOfTheDay').val($("#projectOfTheDay option:first").val());
                $('#projectOfTheDay').removeAttr('required');
            } else {
                $('#projectOfTheDay').prop('disabled', false);
                $('#projectOfTheDay').attr('required', 'required');
            }
        });

        $("#btnFindProject").click(function (e) {
            e.preventDefault();
            bvp.selectProjectId(function (projectId) {
                $("#projectOfTheDay").val(projectId);
            });

        });

        let logos = [];
        $('#logos').on('click', 'button.delete-logo', function(e) {
            let newlogos = logos.splice(0);
            let $this = $(this);
            let idx = $this.data('idx');
            newlogos.splice(idx, 1);
            updateLogos(newlogos);
        });

        $.get({
            url: "${createLink(controller: 'frontPage', action: 'getLogos')}",
            dataType: 'json'
        }).done(function(data, textStatus, jqXHR) {
            logos = data;
            setLogos(data);
        }).fail(function(jqXHR, textStatus, errorThrown) {
            alert("error gettings logos"); //todo
        });

        function updateLogos(logos) {
            $.post({
                url: "${createLink(controller: 'frontPage', action: 'updateLogoImages')}",
                data: JSON.stringify(logos),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json'
            }).done(function(data, textStatus, jqXHR) {
                logos = data;
                setLogos(data);
            }).fail(function(jqXHR, textStatus, errorThrown) {
                alert('error updating logos'); // todo
            });
        }

        function setLogos(logos) {
            let $logos = $('#logos');
            $logos.empty();

            if (logos && logos.length > 0) {
                $.each(logos, function(i, logo) {
                    mu.appendTemplate($logos, 'logo-item', { src: logo, idx: i });
                });
            } else {
                $logos.append('<div class="text-muted">No logos uploaded</div>');
            }
        }

        const systemMessageMax = 255;
        $('#count_message').html($('#systemMessage').val().length + ' / ' + systemMessageMax );
        $('#hero_count_message').html($('#heroImageAttribution').val().length + ' / ' + systemMessageMax );

        $('#systemMessage').keyup(function() {
            let text_length = $('#systemMessage').val().length;
            $('#count_message').html(text_length + ' / ' + systemMessageMax);
        });

        $('#heroImageAttribution').keyup(function() {
            let text_length = $('#heroImageAttribution').val().length;
            $('#hero_count_message').html(text_length + ' / ' + systemMessageMax);
        });
    });

</asset:script>

</body>
</html>
