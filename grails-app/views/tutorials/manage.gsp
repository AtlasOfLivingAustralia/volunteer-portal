<%@ page import="au.org.ala.volunteer.Institution" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'tutorial.name.label', default: 'Tutorial')}"/>
    <title><cl:pageTitle title="${g.message(code:"tutorial.manage.label", default:"Manage Tutorials")}" /></title>

    <style>
        .tutorial-status {
            padding-left: 0.2rem;
            padding-right: 0.2rem;
        }
    </style>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'tutorial.manage.label', default: 'Manage Tutorials')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]
    %>

    <cl:ifAdmin>
        <a class="btn btn-primary" href="${createLink(action: "create")}">
            <i class="bi bi-plus-lg" aria-hidden="true"></i> Add Tutorial
        </a>
        <cl:ifSiteAdmin>
        <g:if test="${digivolTutorials}">
        <a class="btn btn-sm btn-outline-secondary" href="${createLink(controller: 'tutorials', action: "manage")}">
            <i class="bi bi-arrow-left" aria-hidden="true"></i> Back to Tutorials
        </a>
        </g:if>
        <g:else>
        <a class="btn btn-sm btn-outline-secondary" href="${createLink(controller: 'tutorials', action: "manage", params: [digivolTutorials: true])}">
            DigiVol Tutorial List
        </a>
        </g:else>
        </cl:ifSiteAdmin>
    </cl:ifAdmin>
</cl:headerContent>
<div class="container" role="main">
    <div class="card">
        <div class="card-body">
            <p>
                This page is your expedition management console. It lists all expeditions within your institution, displaying
                information such as active and archive status and disk usage.<br/>
                <a data-bs-toggle="collapse" href="#collapseInformation" aria-expanded="false"
                   aria-controls="collapseInformation">Click here for more information</a>.
            </p>
            <div class="collapse" id="collapseInformation">
                <div class="card card-body">
                    <p>
                        This tool provides useful information about the tutorial and allows you to perform a number of
                        functions on your tutorial.
                    </p>
                    <p>
                        You can filter tutorials by Institution (if you have access to more than one), status or by tutorial name.
                    </p>
                    <ul>
                        <li><b>Status filter:</b> To filter the tutorial list by it's active status,
                        select a status from the filter select list.</li>
                        <li><b>Tutorial Name search:</b> To filter the list with a search term, enter a key word and
                        press enter or click the search icon.</li>
                    </ul>
                    <p><b>Actions:</b></p>
                    <ul>
                        <li><b>Edit:</b> Click on the pencil edit button to access the tutorial's details and settings.
                        This will also display a list of expeditions that the tutorial has been linked with.</li>
                        <li><b>Activate/Deactivate:</b> Click on the toggle action button to toggle the tutorial's
                        activity status. Inactive tutorials are hidden from transcribers.</li>
                        <li><b>Delete:</b> Click on the rubbish bin button to do delete the tutorial. <br/>
                            <b>Note:</b> This action is final and not reversible.</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <g:if test="${!params.migrate}">
            <div class="row g-2">
                <div class="col-md-6">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="Tutorials" placeholder="Search tutorials..." />


                </div>
                <div class="col-md-6">
                    <g:select class="form-select institutionFilter" name="institutionFilter" from="${institutionList}"
                              optionKey="id"
                              value="${params?.institutionFilter}" noSelection="['':'- Filter by Institution -']" />


                </div>
            </div>
            <div class="row g-2" style="margin-top: 8px;">
                <div class="col-md-6">

                    <g:select class="form-select statusFilter" name="statusFilter" from="${statusFilterList}"
                              optionKey="key" optionValue="value"
                              value="${params?.statusFilter}" noSelection="['':'- Filter by Status -']" />
                </div>

                <div class="col-md-6 text-end">
                    <a class="btn btn-sm btn-outline-secondary"
                       href="${createLink(controller: 'tutorials', action: 'manage', params: [reset: true, digivolTutorials: digivolTutorials])}">Reset</a>
                </div>

            </div>
            </g:if>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: tutorialListSize ?: 0, format: '###,###')} Tutorials found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="name"
                                              title="${message(code: 'tutorial.name.label')}"
                                              params="${params}"/>

                            <g:sortableColumn property="status" class="text-center"
                                              title="${message(code: 'tutorial.status.label')}"
                                              params="${params}"/>

                            <g:sortableColumn property="dateCreated" params="${params}"
                                              title="${message(code: 'tutorial.dateCreated.label')}"/>

                            <g:sortableColumn property="lastUpdated" params="${params}"
                                              title="${message(code: 'tutorial.lastUpdated.label')}"/>

                            <th><span class="visually-hidden">Actions</span></th>

                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${tutorialList}" status="i" var="tutorial">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}" data-tutorial-id="${tutorial.id}">
                                <td style="vertical-align: middle; width: 65%;">
                                    <g:set var="editParams" value="[migrate: params.migrate ?: false]"/>
                                    <cl:ifSiteAdmin>
                                        <g:if test="${digivolTutorials}">
                                            <g:set var="editParams" value="[digivolTutorials: true, migrate: params.migrate ?: false]"/>
                                        </g:if>
                                    </cl:ifSiteAdmin>
                                    <g:link action="edit" id="${tutorial.id}" title="Edit Tutorial" alt="Edit" params="${editParams}">
                                        ${fieldValue(bean: tutorial, field: "name")}
                                    </g:link>
                                </td>

                                <td class="text-nowrap">
                                    <g:if test="${!tutorial.isActive}">
                                        <web:badge badge="inactive" class="me-1">Inactive</web:badge>
                                    </g:if>
                                    <g:if test="${tutorial.projects.size() > 0}">
                                        <web:badge badge="tutorial-linked" class="me-1">Linked</web:badge>
                                    </g:if>
                                    <g:else>
                                        <web:badge badge="no-tutorial" class="border border-danger me-1">Not Linked</web:badge>
                                    </g:else>
                                </td>

                                <td style="vertical-align: middle; white-space: nowrap;"><g:formatDate type="date" style="medium" date="${tutorial.dateCreated}"/></td>

                                <td style="vertical-align: middle; white-space: nowrap;"><g:formatDate type="date" style="medium" date="${tutorial.lastUpdated}"/></td>

                                <td class="text-end" style="white-space: nowrap;">
                                    <div class="btn-group btn-group-sm" role="group" aria-label="Tutorial Actions">
                                        <!-- Toggle Status -->
                                        <g:if test="${!tutorial.isActive}">
                                            <a class="btn btn-sm btn-light border toggle-tutorial-status" alt="Activate" title="Activate Tutorial" aria-label="Activate Tutorial"><i class="bi bi-toggle-off" aria-hidden="true"></i></a>
                                        </g:if>
                                        <g:else>
                                            <a class="btn btn-sm btn-light border toggle-tutorial-status" alt="Deactivate" title="Deactivate Tutorial" aria-label="Deactivate Tutorial"><i class="bi bi-toggle-on" aria-hidden="true"></i></a>
                                        </g:else>

                                        <!-- View PDF -->
                                        <a class="btn btn-sm btn-light border" target="_blank" alt="View Tutorial" title="View Tutorial" aria-label="View Tutorial"
                                            href="<cl:tutorialLink tutorial="${tutorial}" linkOnly="true"/>"><i class="bi bi-box-arrow-up-right" aria-hidden="true"></i></a>

                                        <!-- Delete -->
                                        <button role="button" class="btn btn-danger btn-sm delete-tutorial"
                                                data-tutorial-name="${tutorial.name}"
                                                data-href="${createLink(controller: "tutorials", action: "delete", id: tutorial.id, params: [digivolTutorials: digivolTutorials])}"
                                                title="Delete Tutorial" aria-label="Delete Tutorial"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>

                    <cl:paginate total="${tutorialListSize ?: 0}" action="manage" params="${params}"/>

                </div>
            </div>
        </div>
    </div>
</div>
<asset:script type="text/javascript">
    jQuery(function($) {
        $.extend({
            postGo: function(url, params) {
                var $form = $("<form>")
                    .attr("method", "post")
                    .attr("action", url);
                $.each(params, function(name, value) {
                    $("<input type='hidden'>")
                        .attr("name", name)
                        .attr("value", value)
                        .appendTo($form);
                });
                $form.appendTo("body");
                $form.submit();
            }
        });

        $('.delete-tutorial').click(function(e) {
            var $this = $(this);
            var href = $this.attr('data-href');
            var name = $this.attr('data-tutorial-name');
            let warningText = "Are you sure you wish to delete the tutorial titled: " + name
                + "? This action is permanent!";
            bvp.confirm(warningText, function() {
                $.postGo(href);
            });
        });

        $("#searchbox").keydown(function(e) {
            if (e.keyCode === 13) {
                doTutorialSearch();
            }
        });

        $("#btnSearch").click(function(e) {
            e.preventDefault();
            doTutorialSearch();
        });

        $('.statusFilter').change(function() {
            updateFilter('statusFilter', $(this).val());
        });

        $('.institutionFilter').change(function() {
            updateFilter('institutionFilter', $(this).val());
        });

        function doTutorialSearch() {
            updateFilter('q', $("#searchbox").val());
        }

        function updateFilter(name, value) {
            const query = new URLSearchParams(window.location.search);
            query.set(name, value);
            query.delete('offset');
            query.delete('reset');
            window.location = "${createLink(controller: 'tutorials', action: 'manage')}?" + query.toString();
        }

        $(".toggle-tutorial-status").click(function (e) {
            e.preventDefault();

            const tutorialId = $(this).closest('tr').attr("data-tutorial-id");
            let url = "${createLink(controller: 'tutorials', action: 'toggleTutorialStatus')}/" + tutorialId;
            const paramString = getQueryStringParams();
            if (paramString) url += "?" + paramString;
             // console.log("url: " + url);

            $('<form/>', { action: url, method: 'POST' }).append(
                $('<input>', {type: 'hidden', id: 'verifyId', name: 'verifyId', value: tutorialId})
            ).appendTo('body').submit();
        });

        function getQueryStringParams() {
            const params = new URLSearchParams(window.location.search);
            let institution = params.get('institutionFilter');
            let q = params.get('q');
            let statusFilter = params.get('statusFilter');
            let digivolTutorials = params.get('digivolTutorials');

            let paramString = "", s = false;
            if (institution) {
                paramString += (s ? "&" : "") + "institutionFilter=" + institution;
                s = true;
            }
            if (q) {
                paramString += (s ? "&" : "") + "q=" + q;
                s = true;
            }
            if (statusFilter) {
                paramString += (s ? "&" : "") + "statusFilter=" + statusFilter;
                s = true;
            }
            if (digivolTutorials) {
                paramString += (s ? "&" : "") + "digivolTutorials=" + digivolTutorials;
            }
            return paramString;
        }

});
</asset:script>
</body>
</html>
