<div class="row">
<g:each in="${projects}" var="projectSummary" status="i">
    <div class="col-12 col-lg-6">
        <div class="thumbnail shadow-sm">
                <div class="${projectSummary.project?.inactive ? 'expedition-inactive' : ''} position-relative">
                    <cl:ifInstitutionAdmin institution="${projectSummary.project.institution}">
                        <div class="position-absolute top-0 end-0 p-2" style="z-index: 2;">
                            <div class="dropdown">
                                <button type="button" class="btn btn-sm btn-light border-secondary dropdown-toggle shadow-sm" id="dropdownSettings${projectSummary.project.id}" data-bs-toggle="dropdown" href="#" aria-label="Expedition settings">
                                    <i class="bi icon-lg bi-gear-fill" aria-hidden="true"></i>
                                </button>
                                <ul class="dropdown-menu dropdown-menu-end bg-white shadow" aria-labelledby="dropdownSettings${projectSummary.project.id}">
                                    <li>
                                        <a href="${createLink(controller: 'project', action: 'edit', id: projectSummary.project.id)}"
                                           class="dropdown-item"><i class="bi bi-gear-fill" aria-hidden="true"></i>&nbsp;<g:message code="expedition.settings.label" /></a>
                                    </li>
                                    <li>
                                        <a href="${createLink(controller: 'task', action: 'projectAdmin', id: projectSummary.project.id)}"
                                           class="dropdown-item"><i class="bi bi-wrench" aria-hidden="true"></i>&nbsp;<g:message code="expedition.administration.label" /></a>
                                    </li>
                                </ul>
                            </div>
                        </div>
                    </cl:ifInstitutionAdmin>
                <g:link controller="project" action="index" class="thumbImg" id="${projectSummary.project?.id}">
                    <cl:featuredImage project="${projectSummary.project}"
                                      preLoad="true"
                                      class="img-fluid cropme"
                                      style="width: 100%; height: 236px;"
                                      data-error-url="${resource(file: '/banners/default-expedition-large.jpg')}"/>
                </g:link>
                <g:render template="/project/projectSummary" model="[projectSummary: projectSummary, includeDescription: false, extraParams: extraParams]" />
                </div>
        </div>
    </div>
    <g:if test="${(i+1) % 2 == 0}"><div class="d-none d-lg-block"></div></g:if>
</g:each>
<g:if test="${!disablePagination}">

    <cl:paginate total="${filteredProjectsCount}" id="${params.id}" params="${[q: params.q] + (extraParams ?: [:])}"/>

</g:if>
</div>