<%@ page import="au.org.ala.volunteer.User; au.org.ala.volunteer.Task" %>
<table class="table table-sm table-hover align-middle border-top task-table">
    <thead class="table-light">
    <tr class="fs-7 text-uppercase text-muted border-bottom">
        <g:sortableColumn property="id" width="30%" style="padding: 0.9em;"
                          title="${message(code: 'task.externalIdentifier.label', default: 'External Id')}"
                          params="${[q: params.q]}"/>

        <g:each in="${extraFields}"
                var="field"><th style="padding: 0.9em;">${field.key?.capitalize().replaceAll(~/([a-z])([A-Z])/, '$1 $2')}</th></g:each>

    <g:if test="${projectInstance.requiredNumberOfTranscriptions > 1}">
                <g:sortableColumn property="numberOfMatchingTranscriptions" style="padding: 0.9em;"
                                  title="${message(code: 'task.transcriber.matching.label', default: 'Transcriber/Matching')}"
                                  params="${[q: params.q]}"/>
    </g:if>
    <g:else>
        <th style="padding: 0.9em;">${message(code: 'task.fullyTranscribedBy.label', default: 'Transcriber')}</th>
    </g:else>

        <g:sortableColumn property="fullyValidatedBy" style="padding: 0.9em;"
                          title="${message(code: 'task.fullyValidatedBy.label', default: 'Validated By')}"
                          params="${[q: params.q]}"/>

        <g:sortableColumn property="isValid"
                          title="${message(code: 'task.isValid.label', default: 'Validation Status')}"
                          params="${[q: params.q]}" style="text-align: center; padding: 0.9em;"/>

        <th style="text-align: center; padding: 0.9em;">Action</th>

    </tr>
    </thead>
    <tbody>
    <g:each in="${taskInstanceList}" status="i" var="taskInstance">
        <tr>

            <td class="text-truncate" style="max-width: 400px; padding: 0.9em;">
                <g:link controller="task" action="showDetails" id="${taskInstance.id}" title="${g.message(code: 'task.details.button.label')}" aria-label="${g.message(code: 'task.details.button.label')}"><i
                        class="bi bi-card-list" aria-hidden="true"></i></g:link>
                ${taskInstance.externalIdentifier}
                <g:set var="lastView" value="${lockedMap[taskInstance.id]}"/>
                <g:set var="disableLink" value="" />
                <g:if test="${lastView}">
                    <g:set var="disableLink" value="disabled='disabled'" />
                    <i class="bi bi-lock-fill lastViewedTask" title="Locked by ${lastView.userId}"
                       viewedTaskId="${lastView.id}"></i>
                </g:if>
            </td>

            <g:each in="${extraFields}" var="field">
                <td style="padding: 0.9em;">
                    %{-- Use superceded field or the first row--}%
                    ${field?.value[taskInstance.id]?.value?.getAt(0)}
                </td>
            </g:each>

            <td style="padding: 0.9em;">
                <cl:transcriberNames task="${taskInstance}" requiredTranscriptions="${projectInstance.requiredNumberOfTranscriptions}"/>
            </td>

            <td style="padding: 0.9em;">
                <g:if test="${taskInstance.fullyValidatedBy}">
                    <g:set var="thisUser" value="${User.findByUserId(taskInstance.fullyValidatedBy)}"/>
                    <g:link controller="user" action="show" id="${thisUser?.id}"><cl:userDetails id="${taskInstance.fullyValidatedBy}"
                                                                                                displayName="true"/></g:link>
                </g:if>
            </td>

            <td style="text-align: center; padding: 0.9em;">
                <g:if test="${taskInstance.isValid == true}"><!-- &#10003; --> Validated</g:if>
                <g:elseif test="${taskInstance.isValid == false}"><!-- &#10005; --> In Progress</g:elseif>
                <g:else><!-- &#8211; -->
                    <g:if test="${taskInstance.isFullyTranscribed}">
                        Transcribed
                    </g:if>
                    <g:else>
                        New
                    </g:else>
                </g:else>
            </td>

            <td class="text-end">
                <g:if test="${taskInstance.project.archived}">
                    <a class="btn btn-sm btn-light border" href="${createLink(controller: 'task', action: 'showDetails', id: taskInstance.id)}" aria-label="View Data">
                        <i class="bi bi-table" title="View Data" aria-hidden="true"></i>
                    </a>
                </g:if>
                <g:else>
                    %{-- Validated/Review --}%
                    <g:if test="${taskInstance.fullyValidatedBy}">
                        <g:if test="${taskInstance.isValid}">
                            <a class="btn btn-sm btn-light border" ${disableLink} href="${disableLink ? '#' : createLink(controller: 'validate', action: 'task', id: taskInstance.id)}" aria-label="Review">
                                <i class="bi bi-eye-fill" title="Review" aria-hidden="true"></i>
                            </a>
                        </g:if>
                        <g:else>
                            <a class="btn btn-sm btn-light border" ${disableLink} href="${disableLink ? '#' : createLink(controller: 'validate', action: 'task', id: taskInstance.id)}" aria-label="Complete Validation">
                                <i class="bi bi-check-lg" title="Complete Validation" aria-hidden="true"></i>
                            </a>
                        </g:else>
                    </g:if>
                    %{-- Transcribed --}%
                    <g:elseif test="${taskInstance.isFullyTranscribed}">
                        <a class="btn btn-sm btn-light border" ${disableLink} href="${disableLink ? '#' : createLink(controller: 'validate', action: 'task', id: taskInstance.id)}" aria-label="Validate">
                            <i class="bi bi-check-lg" title="Validate" aria-hidden="true"></i>
                        </a>
                    </g:elseif>
                    %{-- Not Transcribed --}%
                    <g:else>
                        <a class="btn btn-sm btn-light border" ${disableLink} href="${disableLink ? '#' : createLink(controller: 'transcribe', action: 'task', id: taskInstance.id)}" aria-label="Transcribe">
                            <i class="bi bi-pencil-fill" title="Transcribe" aria-hidden="true"></i>
                        </a>
                    </g:else>
                </g:else>
            </td>

        </tr>
    </g:each>
    </tbody>
</table>

<cl:paginate total="${taskQueryTotal}" id="${params?.id}" params="${[q: params.q]}"/>
