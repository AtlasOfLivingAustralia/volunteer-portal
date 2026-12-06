<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}">
    <g:set var="entityName" value="${message(code: 'newsItem.label', default: 'News Item')}" />
    <title><cl:pageTitle title="${g.message(code:"newsItem.manage.label", default:"Manage News Items")}" /></title>

</head>

<body class="admin">
<cl:headerContent title="${message(code: 'newsItem.manage.label')}" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label')]
        ]
    %>

    <a class="btn btn-primary" href="${createLink(action: "create")}">
        <i class="bi bi-plus-lg" aria-hidden="true"></i> Add News Item
    </a>

</cl:headerContent>
<div class="container" role="main">
    <div class="card">
        <div class="card-body">
            <div class="row g-2">
                <div class="col-md-6">
                    <cl:searchBox id="searchbox" value="${params.q}" searchWhat="News Items" placeholder="Search news items..." />

                </div>
                <div class="col-md-5">
                    <g:select class="form-select statusFilter" name="statusFilter" from="${statusFilterList}"
                              optionKey="key" optionValue="value"
                              value="${params?.statusFilter}" noSelection="['':'- Filter by Status -']" />
                </div>

                <div class="col-md-1 text-end">
                    <a class="btn btn-sm btn-outline-secondary"
                       href="${createLink(controller: 'newsItem', action: 'manage')}">Reset</a>
                </div>

            </div>
            <div class="row mb-2">
                <div class="col-md-6" style="margin-top: 20px;margin-left: 5px;">
                    <web:badge badge="default" class="me-1">${formatNumber(number: newsItemCount ?: 0, format: '###,###')} News Items found</web:badge>
                </div>
            </div>
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top admin-data-table">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="title"
                                              title="${message(code: 'newsItem.title.label')}"
                                              params="${params}"/>

                            <g:sortableColumn property="status" class="text-center"
                                              title="${message(code: 'newsItem.status.label')}"
                                              params="${params}"/>

                            <g:sortableColumn property="dateCreated" params="${params}"
                                              title="${message(code: 'default.dateCreated.label')}"/>

                            <g:sortableColumn property="lastUpdated" params="${params}"
                                              title="${message(code: 'default.lastUpdated.label')}"/>

                            <g:sortableColumn property="createdBy" params="${params}"
                                              title="${message(code: 'newsItem.createdBy.label')}"/>

                            <th><span class="visually-hidden">Actions</span></th>

                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${newsItemList}" status="i" var="newsItem">
                            <tr class="${(i % 2) == 0 ? 'even' : 'odd'}" data-news-item-id="${newsItem.id}">
                                <td style="vertical-align: middle; width: 45%;">
                                    <g:link action="edit" id="${newsItem.id}" title="Edit News Item" alt="Edit">
                                        ${fieldValue(bean: newsItem, field: "title")}
                                    </g:link>
                                </td>

                                <!-- status -->
                                <td class="text-center">
                                    <g:if test="${!newsItem.isActive}">
                                        <web:badge badge="inactive" class="me-1">Inactive</web:badge>
                                    </g:if>
                                    <g:else>
                                        <web:badge badge="success" class="me-1">Active</web:badge>
                                    </g:else>
                                    <g:if test="${newsItem.dateExpires < new Date()}">
                                        <web:badge badge="expired" class="border border-danger me-1">Expired</web:badge>
                                    </g:if>
                                </td>

                                <td style="vertical-align: middle; white-space: nowrap;"><g:formatDate type="date" style="medium" date="${newsItem.dateCreated}"/></td>

                                <td style="vertical-align: middle; white-space: nowrap;"><g:formatDate type="date" style="medium" date="${newsItem.lastUpdated}"/></td>

                                <td style="vertical-align: middle; white-space: nowrap;">${newsItem.createdBy.displayName}</td>

                                <td class="text-end" style="white-space: nowrap;">
                                    <div class="btn-group btn-group-sm" role="group" aria-label="News Item Actions">
                                        <!-- Toggle Status -->
                                        <g:if test="${!newsItem.isActive}">
                                            <a class="btn btn-sm btn-light border toggle-news-item-status" alt="Activate" title="Activate News Item" aria-label="Activate News Item"><i class="bi bi-toggle-off" aria-hidden="true"></i></a>
                                        </g:if>
                                        <g:else>
                                            <a class="btn btn-sm btn-light border toggle-news-item-status" alt="Deactivate" title="Deactivate News Item" aria-label="Deactivate News Item"><i class="bi bi-toggle-on" aria-hidden="true"></i></a>
                                        </g:else>

                                        <!-- Delete -->
                                        <button role="button" class="btn btn-sm btn-danger delete-news-item"
                                                data-news-item-title="${newsItem.title}"
                                                data-href="${createLink(controller: "newsItem", action: "delete", id: newsItem.id)}"
                                                title="Delete News Item" aria-label="Delete News Item"><i class="bi bi-x-lg" aria-hidden="true"></i></button>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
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

        $('.delete-news-item').click(function(e) {
            var $this = $(this);
            var href = $this.attr('data-href');
            var name = $this.attr('data-news-item-title');
            let warningText = "Are you sure you wish to delete the news item titled: " + name
                + "? This action is permanent!";
            bvp.confirm(warningText, function() {
                $.postGo(href);
            });
        });

        $("#searchbox").keydown(function(e) {
            if (e.keyCode === 13) {
                doNewsItemSearch();
            }
        });

        $("#btnSearch").click(function(e) {
            e.preventDefault();
            doNewsItemSearch();
        });

        $('.statusFilter').change(function() {
            let filter = $(this).val();
            var url = "${createLink(controller: 'newsItem', action: 'manage')}" +
                "?q=${params.q}&statusFilter=" + filter;
            window.location = url;
        });

        function doNewsItemSearch() {
            var q = $("#searchbox").val();
            var url = "${createLink(controller: 'newsItem', action: 'manage')}" +
                "?statusFilter=${params.statusFilter}&q=" +
                encodeURIComponent(q);
            window.location = url;
        }

        $(".toggle-news-item-status").click(function (e) {
            e.preventDefault();

            const newsItemId = $(this).closest('tr').attr("data-news-item-id");
            let url = "${createLink(controller: 'newsItem', action: 'toggleNewsItemStatus')}/" + newsItemId;
            const paramString = getQueryStringParams();
            if (paramString) url += "?" + paramString;
             // console.log("url: " + url);

            $('<form/>', { action: url, method: 'POST' }).append(
                $('<input>', {type: 'hidden', id: 'verifyId', name: 'verifyId', value: newsItemId})
            ).appendTo('body').submit();
        });

        function getQueryStringParams() {
            const params = new URLSearchParams(window.location.search);
            let q = params.get('q');
            let statusFilter = params.get('statusFilter');

            let paramString = "", s = false;
            if (q) {
                paramString += (s ? "&" : "") + "q=" + q;
                s = true;
            }
            if (statusFilter) {
                paramString += (s ? "&" : "") + "statusFilter=" + statusFilter;
            }
            return paramString;
        }

});
</asset:script>

</body>
</html>