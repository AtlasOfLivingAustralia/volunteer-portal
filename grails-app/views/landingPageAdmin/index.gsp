<%@ page import="au.org.ala.volunteer.DateConstants; au.org.ala.volunteer.AchievementDescription" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'landingPage.label', default: 'Landing Page')}"/>
    <title><g:message code="default.list.label" args="[entityName]"/></title>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.landingPage.label', default: 'Manage Landing Pages')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')]
        ]

    %>

    <g:link class="btn btn-primary" action="create">
        <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add Landing Page
    </g:link>

</cl:headerContent>
<div class="container" role="main">
    <div class="card">
        <div class="card-body">
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="title" mapping="landingPageTitle"
                                              title="${message(code: 'landingPageAdmin.title', default: 'Title')}"/>

                            <g:sortableColumn width="8%" property="enabled" mapping="enabled"
                                              title="${message(code: 'landingPageAdmin.enabled.label', default: 'Enabled')}"/>

                            <g:sortableColumn width="13%" property="projectType" mapping="projectType"
                                              title="${message(code: 'landingPageAdmin.enabled.label', default: 'Expedition Type')}"/>

%{--                            <g:sortableColumn width="20%" property="label.value" mapping="label"--}%
%{--                                              title="${message(code: 'landingPageAdmin.tags.label', default: 'Tags')}"/>--}%

                            <g:sortableColumn width="15%" property="dateCreated" mapping="dateCreated"
                                              title="${message(code: 'landingPageAdmin.dateCreated.label', default: 'Date Created')}"/>

                            <g:sortableColumn width="15%" property="lastUpdated" mapping="lastUpdated"
                                              title="${message(code: 'landingPageAdmin.lastUpdated.label', default: 'Last Updated')}"/>

                            <th><span class="visually-hidden">Actions</span></th>

                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${landingPageInstanceList}" status="i" var="landingPage">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}">
                                <td style="vertical-align: middle;">
                                    <g:link action="edit"
                                                id="${landingPage.id}">${fieldValue(bean: landingPage, field: "title")}</g:link>
                                </td>

                                <td style="vertical-align: middle;">
                                    <g:if test="${fieldValue(bean: landingPage, field: "enabled") == 'true'}">
                                        <web:badge badge="success" class="me-1">Enabled</web:badge>
                                    </g:if>
                                    <g:else>
                                        <web:badge badge="inactive" class="me-1">Inactive</web:badge>
                                    </g:else>
                                </td>

                                <td style="vertical-align: middle;">${landingPage.projectType?.label}</td>

                                <td style="vertical-align: middle;"><g:formatDate format="${DateConstants.DATE_FORMAT_SHORT_REV}"
                                        date="${landingPage.dateCreated}"/></td>

                                <td class="text-nowrap" style="vertical-align: middle;"><g:formatDate
                                        date="${landingPage.lastUpdated}"/></td>

                                <td class="text-end" style="vertical-align: middle;">
                                    <g:form url="[action: 'delete', id: landingPage.id]" method="DELETE">
                                        <button class="btn btn-sm btn-secondary"
                                                type="button"
                                                data-bs-toggle="collapse"
                                                data-bs-target="#rowDetails${i}"
                                                aria-expanded="false"
                                                aria-controls="rowDetails${i}">
                                            View Details
                                        </button>
                                        <button type="button"
                                                class="btn btn-sm btn-danger delete-landingPage"
                                                title="${message(code: 'default.button.delete.label', default: 'Delete')}"
                                                onclick="bvp.confirm('Are you sure you want to delete this landing page?', function () { this.closest('form').submit(); }.bind(this));" aria-label="${message(code: 'default.button.delete.label', default: 'Delete')}">
                                            <i class="bi bi-x-lg" aria-hidden="true"></i>
                                        </button>
                                    </g:form>
                                </td>

                            </tr>
                            <tr>
                                <td colspan="6" class="p-0">
                                    <div id="rowDetails${i}" class="collapse">
                                        <div class="p-3 bg-light">
                                            <h5>Description</h5>
                                            <g:set var="bgurl" value="${landingPage.landingPageImage ? cl.imageUrlPrefix(type: 'landingPage', name: landingPage.landingPageImage) : asset.assetPath(src: 'wildlifespotter.jpg')}" />
                                            <img src="${bgurl}" class="w-400 img-thumbnail rounded float-end align-top" alt="Landing Page Image"/>
                                            <p><markdown:renderHtml text="${landingPage.bodyCopy}" /></p>
                                            <p>
                                                <g:each in="${landingPage.label}" var="l">
                                                    <g:set var="labelClassName" value="${l.category.labelColour ?: 'base'}"/>
                                                    <web:badge badge="${labelClassName}"> ${l.category.name}/${l.value}</web:badge>
                                                </g:each>
                                            </p>
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>

                    <cl:paginate total="${landingPageCount ?: 0}"/>

                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
