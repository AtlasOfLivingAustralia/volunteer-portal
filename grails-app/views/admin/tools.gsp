<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="tools">
    <title><cl:pageTitle title="${message(code: 'default.tools.label', default: 'Tools')}"/></title>
    <asset:stylesheet src="codemirror/codemirror-monokai.css"/>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.tools.label', default: 'Tools')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.tools.label', default: 'Tools')}</h1>
            <p class="text-body-secondary mb-0">Manage system utilities, caches, search indexing and storage diagnostics.</p>
        </div>
    </div>
</cl:adminHeaderContent>

<div class="row g-4 mb-4">
    <div class="col-lg-4">
        <section class="card shadow-sm h-100">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">General</h2>
            <div class="card-body">
                <p class="small text-body-secondary">Access mapping and picklist tools, or update users from the authorisation service.</p>
                <div class="d-flex flex-wrap gap-2">
                    <a href="${createLink(action: 'mappingTool')}" class="btn btn-outline-secondary">Mapping tool</a>
                    <a href="${createLink(controller: 'picklist', action: 'list')}" class="btn btn-outline-secondary">Show all picklists</a>
                    <g:link action="updateUsers" class="btn btn-outline-secondary">Update users from Auth</g:link>
                </div>
            </div>
        </section>
    </div>
    <div class="col-lg-4">
        <section class="card shadow-sm h-100">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Caches</h2>
            <div class="card-body">
                <p class="small text-body-secondary">Clear cached pages or entities.</p>
                <div class="d-flex flex-wrap gap-2">
                    <a href="${createLink(action: 'clearPageCaches')}" class="btn btn-outline-secondary">Clear page caches</a>
                    <a href="${createLink(action: 'clearAllCaches')}" class="btn btn-outline-secondary">Clear entity caches</a>
                </div>
            </div>
        </section>
    </div>
    <div class="col-lg-4">
        <section class="card shadow-sm h-100">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">S3 Configuration</h2>
            <div class="card-body">
                <p class="small text-body-secondary">Check the current storage configuration and connectivity.</p>
                <div class="d-flex align-items-center gap-2">
                    <button id="test-s3" type="button" class="btn btn-outline-secondary" data-href="${createLink(action: 'testS3')}">Test S3</button>
                    <span id="test-s3-spinner" class="d-none"><cl:spinner/></span>
                </div>
                <div id="test-s3-results" class="d-none mt-3">
                    <div id="test-s3-message" class="alert" role="alert"></div>
                    <div class="table-responsive">
                        <table class="table table-sm">
                            <tbody>
                            <tr><th scope="row">Status</th><td id="test-s3-status"></td></tr>
                            <tr><th scope="row">Enabled</th><td id="test-s3-enabled"></td></tr>
                            <tr><th scope="row">Region</th><td id="test-s3-region"></td></tr>
                            <tr><th scope="row">Bucket</th><td id="test-s3-bucket"></td></tr>
                            <tr><th scope="row">Auth Mode</th><td id="test-s3-auth-mode"></td></tr>
                            </tbody>
                        </table>
                    </div>
                    <pre id="test-s3-json" class="small overflow-auto mb-0"></pre>
                </div>
            </div>
        </section>
    </div>
</div>

<section class="card shadow-sm">
    <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">Full Text Index</h2>
    <div class="card-body">
        <div class="alert alert-warning" role="alert">
            These functions will overwrite the current indexes with new values. This could take some time.
        </div>
        <div class="d-flex flex-wrap align-items-center gap-2 mb-4">
            <button type="button" class="confirmation-required btn btn-warning" data-href="${createLink(action: 'reindexAllTasks')}"
                    data-message="reindex all Task objects?  This will take a long time.">Reindex all tasks</button>
            <button type="button" class="confirmation-required btn btn-warning" data-href="${createLink(action: 'rebuildIndex')}"
                    data-message="destroy and recreate the search index?  This will take a long time.">Recreate index</button>
            <span class="small text-body-secondary ms-lg-2">Background queue length: <span id="queueLength"><cl:spinner/></span></span>
        </div>
        <g:form method="GET" action="testQuery">
            <fieldset>
                <legend class="fs-6 fw-semibold">Raw Search Query</legend>
                <div id="set-query" class="d-flex flex-wrap gap-2 mb-3">
                    <button id="match_all" type="button" class="btn btn-sm btn-outline-secondary" data-query="matchAll">Match All</button>
                    <button id="project_name" type="button" class="btn btn-sm btn-outline-secondary" data-query="projectName">Project Name</button>
                    <button id="project_id" type="button" class="btn btn-sm btn-outline-secondary" data-query="projectId">Project Id</button>
                    <button id="task_id" type="button" class="btn btn-sm btn-outline-secondary" data-query="taskId">Task Id</button>
                </div>
                <div class="row g-3">
                    <div class="col-xl-6">
                        <label class="form-label fw-semibold" for="query">Query text</label>
                        <textarea class="form-control" id="query" name="query" rows="10">{
        "query_string": {
            "query": "query string"
        }
    }</textarea>
                    </div>
                    <div class="col-xl-6">
                        <label class="form-label fw-semibold" for="aggregation">Aggregation</label>
                        <textarea class="form-control" id="aggregation" name="aggregation" rows="10">{
        "&lt;aggregation_name>" : {
            "&lt;aggregation_type>" : {
                &lt;aggregation_body>
            }
            [,"aggregations" : { [&lt;sub_aggregation>]+ } ]?
        }
        [,"&lt;aggregation_name_2>" : { ... } ]*
    }</textarea>
                    </div>
                    <div class="col-md-6 col-xl-4">
                        <label class="form-label fw-semibold" for="searchType">Search Type</label>
                        <select id="searchType" class="form-select" name="searchType">
                            <option value="dfs_query_then_fetch">DFS Query then Fetch</option>
                            <option value="dfs_query_and_fetch">DFS Query and Fetch</option>
                            <option value="query_then_fetch" selected>Query then Fetch</option>
                            <option value="query_and_fetch">Query and Fetch</option>
                            <option value="scan">Scan</option>
                            <option value="count">Count</option>
                        </select>
                    </div>
                </div>
                <div class="mt-3">
                    <g:submitButton class="btn btn-primary" name="submitQuery" value="Run Query"/>
                </div>
            </fieldset>
        </g:form>
    </div>
</section>

<asset:javascript src="codemirror/codemirror-js-sublime" asset-defer="" />
<asset:script type='text/javascript'>

    jQuery(function ($) {
        $('button.confirmation-required').click(function (e) {
            bvp.confirmSafe("Are you sure you want to " + e.target.dataset.message, function () {
                window.open(e.target.dataset.href, "_self");
            });
        });
    });

</asset:script>
<asset:script type='text/javascript'>


        $(document).ready(function() {
            updateQueueLength();
            setInterval(updateQueueLength, 5000);
        });

        function updateQueueLength() {
            $.ajax("${createLink(controller: 'ajax', action: 'getUpdateQueueLength')}").done(function(results) {
                $("#queueLength").html(results.queueLength);
            });
        }

        $('#test-s3').click(function(e) {
            e.preventDefault();

            var $button = $(this);
            var $spinner = $('#test-s3-spinner');
            var $results = $('#test-s3-results');
            var $message = $('#test-s3-message');

            $button.prop('disabled', true);
            $spinner.removeClass('d-none');
            $results.addClass('d-none');

            $.ajax({
                url: $button.data('href'),
                dataType: 'json'
            }).done(function(results) {
                var status = results.status || 'UNKNOWN';
                var alertClass = status === 'READY' ? 'alert-success' : (status === 'DISABLED' || status === 'UNCHECKED' ? 'alert-warning' : 'alert-danger');

                $message
                    .removeClass('alert-success alert-warning alert-danger')
                    .addClass(alertClass)
                    .text(results.message || 'S3 test completed.');

                $('#test-s3-status').text(status);
                $('#test-s3-enabled').text(results.s3Enabled);
                $('#test-s3-region').text(results.region || '');
                $('#test-s3-bucket').text(results.bucket || '');
                $('#test-s3-auth-mode').text(results.authMode || '');
                $('#test-s3-json').text(JSON.stringify(results, null, 2));
                $results.removeClass('d-none');
            }).fail(function(xhr) {
                $message
                    .removeClass('alert-success alert-warning alert-danger')
                    .addClass('alert-danger')
                    .text('S3 test failed: ' + (xhr.statusText || 'Unexpected error'));

                $('#test-s3-status').text(xhr.status || 'ERROR');
                $('#test-s3-enabled').text('');
                $('#test-s3-region').text('');
                $('#test-s3-bucket').text('');
                $('#test-s3-auth-mode').text('');
                $('#test-s3-json').text(xhr.responseText || '');
                $results.removeClass('d-none');
            }).always(function() {
                $button.prop('disabled', false);
                $spinner.addClass('d-none');
            });
        });

        var qEditor = CodeMirror.fromTextArea(document.getElementById("query"), {
            matchBrackets: true,
            autoCloseBrackets: true,
            mode: "application/json",
            lineWrapping: true,
            theme: 'monokai'
        });
        var aEditor = CodeMirror.fromTextArea(document.getElementById("aggregation"), {
            matchBrackets: true,
            autoCloseBrackets: true,
            mode: "application/json",
            lineWrapping: true,
            theme: 'monokai'
        });


        var queries = {
            matchAll: { q: { "match_all": { } }, a: null },
            projectId: { q: { "constant_score": { "filter": { "term" : { "projectid" : 0 } } } } },
            projectName: { q: { "constant_score": { "filter": { "term" : { "project.name" : "<project name>" } } } } },
            taskId: { q: { "constant_score": { "filter": { "term" : { "id" : 0 } } } } }
        }

        $('#set-query').on('click', 'button', function(e) {
            e.preventDefault();
            var q = queries[this.dataset.query];
            qEditor.getDoc().setValue(JSON.stringify(q.q, null, 2));
            aEditor.getDoc().setValue(q.a ? JSON.stringify(q.a, null, 2) : "");
        });

</asset:script>
</body>
</html>
