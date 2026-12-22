<g:set var="externalIdentifierField" value="${profile.fieldDefinitions.find { it.fieldName == 'externalIdentifier' }}"/>
<g:set var="displayFields" value="${profile.fieldDefinitions.findAll { it.fieldName != 'externalIdentifier' }.sort { it.id }}"/>
<div class="card shadow-sm">
    <div class="card-header bg-body-tertiary d-flex flex-wrap align-items-center justify-content-between gap-2">
        <div class="d-flex align-items-center gap-2">
            <h2 class="h6 mb-0">Staged <g:if test="${isAudioProject}">audio samples</g:if><g:else>images</g:else></h2>
            <span class="badge rounded-pill text-bg-light border text-dark">${images.size()}</span>
        </div>

        <div class="d-flex align-items-center gap-2">
            <div class="dropdown">
                <button type="button" class="btn btn-outline-secondary btn-sm dropdown-toggle"
                        id="stagedImagesDropdownMenuButton" data-bs-toggle="dropdown" aria-expanded="false">
                    <i class="bi bi-gear me-1" aria-hidden="true"></i>Actions
                </button>
                <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="stagedImagesDropdownMenuButton">
                    <g:if test="${!isAudioProject}">
                        <li>
                            <button type="button" class="btnStageAddFieldDefinition dropdown-item">
                                <i class="bi bi-plus-lg me-2" aria-hidden="true"></i>Add a column
                            </button>
                        </li>
                        <li><hr class="dropdown-divider"></li>
                    </g:if>
                    <li>
                        <button type="button" id="btnExportTasksCSV" class="dropdown-item">
                            <i class="bi bi-file-earmark-fill me-2" aria-hidden="true"></i>Export staged tasks as CSV
                        </button>
                    </li>
                    <li>
                        <button type="button" id="btnClearStagingArea" class="dropdown-item text-danger">
                            <i class="bi bi-x-lg me-2" aria-hidden="true"></i>Delete all <g:if test="${isAudioProject}">audio samples</g:if><g:else>images</g:else>
                        </button>
                    </li>
                </ul>
            </div>
        </div>
    </div>

    <div class="table-responsive">
            <table class="table table-sm table-hover align-middle mb-0 table-staged-images">
            <thead class="table-light">
            <tr class="small text-uppercase text-muted">
                <th scope="col" class="col-image-file">Image File (External Identifier)</th>
                <g:each in="${displayFields}" var="field">
                    <th scope="col" class="col-extra-data" fieldDefinitionId="${field.id}">
                        <div class="d-flex align-items-center justify-content-between gap-1">
                            <span class="text-truncate">${field.fieldName}<g:if test="${field.recordIndex}">[${field.recordIndex}]</g:if></span>
                            <div class="d-flex align-items-center gap-1 flex-shrink-0">
                                <span class="text-body-secondary fw-normal small">${field.fieldDefinitionType}: ${field.format}</span>
                                <button type="button" class="btnEditField btn btn-link btn-sm p-0 text-secondary"
                                        title="Edit column definition" aria-label="Edit column definition">
                                    <i class="bi bi-pencil-square" aria-hidden="true"></i>
                                </button>
                                <button type="button" class="btnDeleteField btn btn-link btn-sm p-0 text-danger"
                                        title="Remove column" aria-label="Remove column">
                                    <i class="bi bi-x-lg" aria-hidden="true"></i>
                                </button>
                            </div>
                        </div>
                    </th>
                </g:each>
                <th scope="col" class="col-row-action text-end"><span class="visually-hidden">Remove</span></th>
            </tr>
            </thead>
            <tbody>
                <g:each in="${images}" var="image">
                    <tr>
                        <td class="col-image-file">
                            <a href="${image.url}" class="d-block text-truncate font-monospace small text-decoration-none"
                               title="${image.name}">${image.name}</a>
                            <g:if test="${externalIdentifierField}">
                                <g:set var="externalIdentifier" value="${image.valueMap[externalIdentifierField.fieldName + '_' + externalIdentifierField.recordIndex]}"/>
                                <g:if test="${externalIdentifier != image.name}">
                                    <div class="small text-muted">External Identifier: ${externalIdentifier}</div>
                                </g:if>
                            </g:if>
                            <g:if test="${image.shadowFiles}">
                                <ul class="list-unstyled small ms-2 mb-0">
                                    <g:each in="${image.shadowFiles}" var="shadow">
                                        <li>
                                            <web:badge badge="neutral" element="div">
                                                <i class="bi bi-chevron-right" aria-hidden="true"></i>
                                                <%= shadow.stagedFile.name.replace(shadow.fieldName, "<em>${shadow.fieldName}</em>")%>
                                                <button type="button" class="btnDeleteShadowFile btn btn-sm btn-danger"
                                                        title="Delete shadow file ${shadow.stagedFile.name}"
                                                        filename="${shadow.stagedFile.name}" aria-label="Delete shadow file ${shadow.stagedFile.name}">
                                                    <i class="bi bi-x-lg" aria-hidden="true"></i>
                                                </button>
                                            </web:badge>
                                        </li>
                                    </g:each>
                                </ul>
                            </g:if>
                        </td>
                        <g:each in="${displayFields}" var="field">
                            <td class="col-extra-data">
                                <span class="d-block text-truncate small">${image.valueMap[field.fieldName + "_" + field.recordIndex]}</span>
                            </td>
                        </g:each>
                        <td class="col-row-action text-end">
                            <button type="button" title="Delete image" class="btn btn-outline-danger btn-sm btnDeleteImage"
                                    imageName="${image.name}" aria-label="Delete image">
                                <i class="bi bi-trash3" aria-hidden="true"></i>
                            </button>
                        </td>
                    </tr>
                </g:each>
            </tbody>
            </table>
    </div>
</div>
