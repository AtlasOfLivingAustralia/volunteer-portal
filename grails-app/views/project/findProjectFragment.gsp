
<div class="mb-3">
    <div class="input-group">
        <span class="input-group-text bg-white border-end-0 text-muted"><i class="bi bi-search" aria-hidden="true"></i></span>
        <label class="visually-hidden" for="search">Search Expeditions</label>
        <input type="text" class="form-control border-start-0 ps-0" placeholder="Search Expeditions..." name="search" id="search">
        <button class="btn btn-outline-primary" id="btnSearchProjects" type="button">Search</button>
    </div>
    <div class="form-text">Searches active, non-archived expeditions only.</div>
</div>
<div class="mb-3">

</div>

<div id="searchResults" style="height: 300px; overflow-y: auto">
</div>

<script>

    $("#search").keypress(function (e) {
        if (e.keyCode === 13) {
            e.preventDefault();
            doProjectSearch();
        }
    });

    $("#btnSearchProjects").click(function (e) {
        e.preventDefault();
        doProjectSearch();
    });

    function doProjectSearch() {
        $("#searchResults").html('<cl:spinner/>' + " Searching...");
        $.ajax("${createLink(action:"findProjectResultsFragment")}?q=" + $("#search").val()).done(function (content) {
            $("#searchResults").html(content);
        });
    }

    $("#btnCancelProjectSearch").click(function (e) {
        e.preventDefault();
        bvp.hideModal();
    });

</script>