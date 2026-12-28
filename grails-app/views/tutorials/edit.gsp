<%@ page import="au.org.ala.volunteer.TutorialsController" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="tutorials">
    <g:set var="entityName" value="${message(code: 'tutorial.name.label', default: 'Tutorial')}"/>
    <title><cl:pageTitle title="${g.message(code: 'default.edit.label', args: [entityName])}" /></title>
    <g:set var="migrate" value="${(params.migrate == 'true' || params.migrate == true)}"/>
    <g:set var="digivolTutorials" value="${(params.digivolTutorials == 'true' || params.digivolTutorials == true)}"/>

    <style>
        .tutorial-text-row {
            padding-top: 0.7rem;
            padding-bottom: 1rem;
        }

        #tutorialFile {
            height: calc(1.5em + 14px);
        }
    </style>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.edit.label', args: [entityName])}" hideTitle="true">
    <%
        def sessionParams = [:] + (session[TutorialsController.SESSION_KEY_TUTORIAL_FILTER] ?: [:])
        if (pageScope.digivolTutorials) sessionParams.digivolTutorials = true
        pageScope.crumbs = [
            [link: createLink(controller: 'tutorials', action: 'manage', params: sessionParams), label: message(code: 'tutorial.manage.label', default: 'Manage tutorials')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.edit.label', args: [entityName])}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<g:hasErrors bean="${tutorial}">
    <g:render template="/common/notificationAlert"
              model="[attachedBean: tutorial, style: 'danger', initiallyVisible: true,
                      alertTitle: message(code: 'default.not.updated.message', default: 'Tutorial could not be updated', args: [entityName, tutorial?.name]),
                      alertDescription: message(code: 'default.alert.description.error',
                              default: 'There were errors with saving your Tutorial. Please review the errors below and try again.', args: [entityName])]"/>
</g:hasErrors>

<div id="edit-tutorial">
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Edit the tutorial details below. You may upload a new PDF to replace the existing file.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form action="update" id="${tutorial?.id}" enctype="multipart/form-data">
        <g:hiddenField name="digivolTutorials" value="${digivolTutorials}"/>
        <div class="row g-4">
            <div class="col-12 d-flex flex-column">
                <section class="card shadow-sm">
                    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityName} details</h2>
                    <div class="card-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="institutionId">Institution<cl:ifNotSiteAdmin><web:requiredStar/></cl:ifNotSiteAdmin></label>
                            <cl:ifSiteAdmin>
                                <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                          optionKey="id" value="${tutorial?.institution?.id}" noSelection="['':'- Select an Institution -']"/>
                                <div class="form-text text-muted">
                                    Leave institution blank for an Admin, site-wide tutorial. If an Institution is selected, the tutorial will only be available to users from that Institution.
                                </div>
                            </cl:ifSiteAdmin>
                            <cl:ifNotSiteAdmin>
                                <g:select class="form-select" name="institutionId" id="institutionId" from="${institutionList}"
                                          optionKey="id" value="${tutorial?.institution?.id}" noSelection="['':'- Select an Institution -']" required="required"/>
                            </cl:ifNotSiteAdmin>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="name">Tutorial name<web:requiredStar/></label>
                            <g:textField class="form-control" maxlength="130" name="name" id="name" value="${tutorial?.name}" required="required"/>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="description">Description</label>
                            <g:textField class="form-control" name="description" maxlength="255" id="description" value="${tutorial?.description}" />
                            <div class="form-text">
                                <p class="text-muted small mb-1">This description will be displayed in the tutorial library. If left blank, a default description will be generated:</p>
                                <blockquote class="col-6 small">${raw(displayDescription)}</blockquote>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="tutorialFileLink">Tutorial File</label>
                            <div class="tutorial-text-row">
                                <cl:tutorialLink tutorial="${tutorial}"><span class="bi bi-file-earmark-fill" aria-hidden="true"></span>&nbsp;${tutorial?.filename}</cl:tutorialLink>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold" for="tutorialFile">Upload New Tutorial File</label>
                            <input type="file" class="form-control" name="tutorialFile" id="tutorialFile" accept="application/pdf,.pdf"/>
                            <div class="form-text text-muted">
                                Upload a new version of the tutorial. This will overwrite the existing version. Only PDF files are accepted.
                            </div>
                        </div>

                        <!-- Read-Only Audit Metadata -->
                        <div class="row g-3 pt-2 border-top mt-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold" for="fileInfo">Tutorial Created</label>
                                <div class="tutorial-text-row">
                                    <g:formatDate date="${tutorial?.dateCreated}" format="dd/MM/yyyy HH:mm:ss" /> by ${tutorial?.createdBy?.displayName}
                                </div>
                            </div>

                            <div class="col-md-6">
                                <label class="form-label fw-semibold" for="fileInfo">Tutorial Last Updated</label>
                                <div class="tutorial-text-row">
                                    <g:if test="${tutorial?.lastUpdated}">
                                    <g:formatDate date="${tutorial?.lastUpdated}" format="dd/MM/yyyy HH:mm:ss" /> by ${tutorial?.updatedBy ? tutorial?.updatedBy?.displayName : 'System (migration)'}
                                    </g:if>
                                    <g:else>
                                        -
                                    </g:else>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>
            </div>
        </div>

        <g:if test="${!migrate}">
            <div class="d-flex align-items-center gap-3 mt-4">
                <g:submitButton name="edit" class="save btn btn-primary px-4 tutorial-upload"
                                value="${message(code: 'default.button.update.label', default: 'Save')}"/>
            </div>
        </g:if>
    </g:form>

    <section class="card shadow-sm mt-4">
        <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Expeditions</h2>
        <div class="card-body">
            <g:if test="${migrate}">
                <p class="text-muted small mb-2">Below is a list of expeditions that potentially have this tutorial linked. Please select the checkbox to confirm which projects to save:</p>
                <p class="text-muted small">If an Institution is not yet selected, selecting the first checkbox will set the Institution to that Expedition's institution.</p>
                <g:hiddenField name="migrate" value="true"/>
            </g:if>
            <g:else>
                <p class="text-muted small">Below is a list of expeditions that this tutorial is currently assigned to:</p>
            </g:else>
            <div class="row" style="max-height: 400px; overflow-y: auto;">
                <g:if test="${migrate}">
                    <table class="table table-striped" id="project-table">
                        <thead>
                        <tr>
                            <th><span class="visually-hidden">Select</span></th>
                            <th>Project</th>
                            <th>Institution</th>
                            <th><a class="autoSelectMatch" title="Auto-check 100% matches">Match Likeliness</a></th>
                        </tr>
                        </thead>
                        <tbody>
                        <g:each in="${projectMatchList}" var="projectMatch">
                            <g:set var="project" value="${projectMatch.project}" />
                            <tr data-institution-id="${project.institution.id}">
                                <td class="col-md-1"><g:checkBox name="projectLink" value="${project.id}" class="projectListItem" checked="false"/></td>
                                <td class="col-md-4"><g:link controller="project" action="editTutorialLinksSettings" id="${project.id}" target="_blank">${project.name}</g:link></td>
                                <td class="col-md-4"><g:link controller="institution" action="index" id="${project.institution.id}" target="_blank">${project.institution.name}</g:link></td>
                                <td class="col-md-3"><span title="Matched Words: [${projectMatch.matchedTokenList}]" class="match-percentage">${projectMatch.matchPercentage}%</span></td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </g:if>
                <g:else>
                    <ul class="list-group list-group-flush">
                    <g:each in="${tutorial?.projects?.sort{ a,b -> a.name <=> b.name }}" var="project">
                        <li class="list-group-item">
                            <g:link controller="project" action="editTutorialLinksSettings" id="${project.id}" target="_blank">${project.name}</g:link>
                        </li>
                    </g:each>
                    </ul>
                </g:else>

                <g:if test="${migrate}">
                <div class="form-group">
                    <div class="col-md-offset-3 col-md-9 tutorial-button-row">
                            <g:submitButton name="edit" class="save btn btn-sm btn-primary tutorial-upload"
                                            value="${message(code: 'default.button.update.label', default: 'Save')}"/>
                    </div>
                </div>
                </g:if>

            </div>
        </div>
    </section>
</div>
<asset:script type="text/javascript">
    $(document).ready(function() {
        <g:if test="${migrate}">
        $('.projectListItem').on('change', function() {
           const $row = $(this).closest('tr');
           const institutionId = $row.data('institution-id');
           const $select = $('#institutionId');
           if (this.checked && $select.val() === '') {
               $select.val(institutionId);
           }
        });

        $('.autoSelectMatch').click(function(e) {
            e.preventDefault();

            $('#project-table tr').each(function() {
                const $row = $(this);
                const matchText = $row.find('.match-percentage').text().trim();
                if (matchText === "100%") {
                    $row.find('.projectListItem').prop('checked', true).trigger('change');
                }
            });
        });
        </g:if>
    });


</asset:script>
</body>
</html>