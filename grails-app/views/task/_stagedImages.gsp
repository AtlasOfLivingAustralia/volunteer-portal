
<div class="row">
    <div class="col-md-12">
        <h3>Staged <g:if test="${isAudioProject}">audio samples</g:if><g:else>images</g:else> (${images.size()})

            <div class="dropdown float-end">
                <a class="btn btn-outline-secondary dropdown-toggle" id="stagedImagesDropdownMenuButton" data-bs-toggle="dropdown" href="#">
                    <i class="bi bi-gear-fill" aria-hidden="true"></i> Actions
                </a>
                <ul class="dropdown-menu" aria-labelledby="stagedImagesDropdownMenuButton">
                    <g:if test="${!isAudioProject}">
                    <li>
                        <a href="#" class="btnStageAddFieldDefinition dropdown-item">
                            <i class="bi bi-plus-lg" aria-hidden="true"></i>&nbsp;Add a column</a>
                    </li>
                    <li class="dropdown-divider"></li>
                    </g:if>
                    <li>
                        <a href="#" id="btnExportTasksCSV" class="dropdown-item"><i class="bi bi-file-earmark-fill" aria-hidden="true"></i>&nbsp;Export staged tasks as CSV</a>
                    </li>
                    <li>
                        <a href="#" id="btnClearStagingArea" class="dropdown-item">
                            <i class="bi bi-x-lg" aria-hidden="true"></i>&nbsp;Delete all <g:if test="${isAudioProject}">audio samples</g:if><g:else>images</g:else></a>
                    </li>
                </ul>
            </div>
        </h3>
    </div>
</div>



<div class="row">
    <div class="col-md-12">
        <table class="table table-hover align-middle border-top">
            <thead class="table-light">
            <tr class="fs-7 text-uppercase text-muted border-bottom">
                <th>
                    <div>&nbsp;</div>
                    Image file
                </th>
                <g:each in="${profile.fieldDefinitions.sort({ it.id })}" var="field">
                    <th fieldDefinitionId="${field.id}" style="vertical-align: bottom;">
                        <div class="text-center display-inline-block">
                            ${field.fieldName}<g:if test="${field.recordIndex}">[${field.recordIndex}]</g:if>
                            <br/>
                            <div class="small">
                                <span style="font-weight: normal">( ${field.fieldDefinitionType}: <b>${field.format}</b> - </span>

                                <button class="btnEditField btn btn-sm btn-outline-secondary" title="Edit column definition" aria-label="Edit column definition">
                                    <i class="bi bi-pencil-fill" aria-hidden="true"></i>
                                </button>
                                <g:if test="${field.fieldName != 'externalIdentifier'}">
                                    <button class="btnDeleteField btn btn-sm btn-danger" title="Remove column" aria-label="Remove column">
                                        <i class="bi bi-x-lg" aria-hidden="true"></i>
                                    </button>
                                </g:if>
                                )
                            </div>
                        </div>
                    </th>
                </g:each>
                <th style="width: 40px">
                </th>
            </tr>
            </thead>
            <tbody class="fs-7">
            <g:each in="${images}" var="image">
                <tr>
                    <td>
                        <a href="${image.url}">${image.name}</a>
                        <g:if test="${image.shadowFiles}">
                            <ul class="nav nav-pills nav-stacked" style="margin-left: 10px">
                                <g:each in="${image.shadowFiles}" var="shadow">
                                    <li>
                                        <web:badge badge="neutral" element="div">
                                            <i class="bi bi-chevron-right" aria-hidden="true"></i> <%= shadow.stagedFile.name.replace(shadow.fieldName, "<em>${shadow.fieldName}</em>")%>
                                            <button class="btnDeleteShadowFile btn btn-sm btn-danger"
                                               title="Delete shadow file ${shadow.stagedFile.name}"
                                               filename="${shadow.stagedFile.name}" aria-label="Delete shadow file ${shadow.stagedFile.name}"><i
                                                    class="bi bi-x-lg" aria-hidden="true"></i></button>
                                        </web:badge>
                                    </li>
                                </g:each>
                            </ul>
                        </g:if>
                    </td>
                    <g:each in="${profile.fieldDefinitions.sort({ it.id })}" var="field">
                        <td>${image.valueMap[field.fieldName + "_" + field.recordIndex]}</td>
                    </g:each>
                    <td>
                        <button title="Delete image" class="btn btn-sm btn-danger btnDeleteImage" imageName="${image.name}" aria-label="Delete image"><i
                                class="bi bi-x-lg" aria-hidden="true"></i></button>
                    </td>
                </tr>
            </g:each>
            </tbody>
        </table>
    </div>
</div>
