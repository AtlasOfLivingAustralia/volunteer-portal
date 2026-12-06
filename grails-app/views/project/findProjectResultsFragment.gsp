

<div class="text-muted small mb-2">Showing ${projectList.size()} results</div>

<div class="list-group">
    <g:each in="${projectList}" var="project">
        <div data-project-id="${project.id}" class="list-group-item search-result-item p-3 d-flex align-items-center gap-3">
            <!-- Thumbnail (Hidden on <576px screens to preserve room) -->
            <cl:featuredImage project="${project}" style="max-height: 75px;" cssClass="rounded project-thumb flex-shrink-0 d-none d-sm-block" alt="Project Thumbnail"/>

            <!-- Project Details (min-width: 0 enables text-truncate inside flexbox) -->
            <div class="flex-grow-1" style="min-width: 0;">
                <div class="d-flex flex-wrap align-items-baseline gap-2 mb-1">
                    <h6 class="mb-0 fw-bold text-dark">${project.name}</h6>
                    <web:badge badge="neutral" class="fw-normal">${project.featuredOwner}</web:badge>
                </div>
                <p class="mb-0 text-muted small text-truncate">
                    ${project.shortDescription}
                </p>
            </div>

            <!-- Select Button -->
            <div class="flex-shrink-0 ms-2">
                <button type="button" class="btn btn-sm btn-outline-primary px-3 btnSelectProject">Select</button>
            </div>
        </div>
    </g:each>
</div>

<g:hiddenField name="selectedProjectId" value=""/>

<script>

    $(".btnSelectProject").click(function (e) {
        e.preventDefault();
        let projectId = $(this).closest("[data-project-id]").attr("data-project-id");
        $("#selectedProjectId").val(projectId);
        bvp.hideModal();
    });

</script>