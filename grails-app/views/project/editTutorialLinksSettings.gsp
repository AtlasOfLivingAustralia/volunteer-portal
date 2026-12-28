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

<div class="row g-4">
    <div class="col-12">
        <section class="card shadow-sm">
            <h2 class="card-header bg-light fs-6 fw-bold mb-0">Introduction</h2>
            <div class="card-body">
                <p>Use this optional content area to give your volunteers helpful information on how to transcribe the expedition tasks. Provide
                some introductory information to your expedition and then select the applicable tutorials from below.</p>

                <p>You can add new tutorials
                <g:link controller="tutorials" action="manage" params="${[institutionFilter: projectInstance.institution.id]}">here</g:link>.</p>

                <g:form method="post">
                    <g:hiddenField name="id" value="${projectInstance?.id}"/>
                    <g:hiddenField name="version" value="${projectInstance?.version}"/>
                    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_TUTORIAL}"/>

                    <div class="mb-3">
                        <g:textArea name="tutorialLinks" class="mce form-control" rows="10" value="${projectInstance?.tutorialLinks}"/>
                    </div>
                </g:form>
            </div>
        </section>
        <div class="d-flex align-items-center gap-3 mt-4">
            <g:actionSubmit class="btn btn-primary" action="updateTutorialLinksSettings"
                            value="${message(code: 'project.update.tutorial.info', default: 'Update Information')}"/>
        </div>
    </div>

    <div class="col-12">
        <section class="card shadow-sm">
            <h2 class="card-header bg-light fs-6 fw-bold mb-0">Select tutorials for your expedition</h2>
            <div class="card-body">
                <p>Select the tutorials you wish to link to this expedition.</p>

                <g:form method="post">
                    <g:hiddenField name="id" value="${projectInstance?.id}"/>
                    <div class="window-500">
                        <table class="table table-striped">
                            <g:each in="${tutorialList}" var="tutorial">
                                <tr>
                                    <td><g:checkBox name="tutorials" value="${tutorial.id}" class="form-check-input" checked="${projectInstance.tutorials.contains(tutorial)}"/></td>
                                    <td class="fs-7 align-middle">${tutorial.name} <cl:tutorialLink tutorial="${tutorial}"/></td>
                                </tr>
                            </g:each>
                        </table>
                    </div>
                </g:form>
            </div>
        </section>
        <div class="d-flex align-items-center gap-3 mt-4">
            <g:actionSubmit class="btn btn-primary" action="updateTutorialsInProject"
                            value="${message(code: 'project.update.tutorial.links', default: 'Update Tutorials')}"/>
        </div>
    </div>
</div>

<asset:javascript src="tinymce-simple" asset-defer=""/>
</body>
</html>
