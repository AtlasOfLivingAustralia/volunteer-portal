<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-reporting"/>
    <title><g:message code="admin.user.report.label" default="User Reporting"/></title>

    <asset:stylesheet src="bootstrap-datepicker"/>
    <style>

    </style>
</head>

<body class="admin">

    <content tag="pageTitle"><g:message code="admin.user.report.label" default="User Reporting"/></content>

    <div class="card" style="margin-top: 5px;">
        <div class="card-body">
            <p>This report has two flavours: Filtered by tag and all users.</p>
            <p><b>Filtered by tag:</b> This report collates users who are tagged by the selected tag and who
            transcribed tasks between the provided start and end dates.</p>
            <p><b>All users:</b> Due to the number of users, this report ignores the start and end date parameters and
            provides a summary of user activity on DigiVol.</p>
        </div>
    </div>

    <g:form action="requestUserReport" method="POST">
        <div class="mb-3 form-group required">
            <label for="dateStart" class="form-label fw-semibold">Date Range</label>
            <div class="col-12">
                <div class="input-daterange input-group" id="datepicker">
                    <label class="visually-hidden" for="dateStart">Start Date</label>
                    <input type="text" class="form-control" value="${defaultStartDate}" id="dateStart" name="dateStart" required="required" />
                    <span class="input-group-text">to</span>
                    <label class="visually-hidden" for="dateEnd">End Date</label>
                    <input type="text" class="form-control" value="${defaultEndDate}" id="dateEnd" name="dateEnd" required="required" />
                </div>
            </div>
        </div>
        <div class="mb-3">
            <label for="labelFilter" class="form-label fw-semibold">Filter by User Tag</label>
            <div class="col-12">
                <div class="input-group">
                    <g:select name="labelFilter"
                              from="${userLabelList}"
                              optionKey="id"
                              class="form-select"
                              optionValue="value"
                              noSelection="['':'- Filter by Tag -']"/>
                </div>
            </div>
        </div>
        <div class="mb-3">
            <g:actionSubmit class="save btn btn-primary" action="requestUserReport"
                            value="${message(code: 'admin.report.button.label', default: 'Generate Report')}"/>
        </div>
    </g:form>

    <div class="row" style="padding-top: 20px;">
        <div class="col-md-12">
            <h4>Your Previous Reports</h4>
        </div>
    </div>
    <div class="row">
        <div class="col-md-12 table-responsive">
            <table class="table table-hover align-middle border-top" id="report-table">
                <thead class="table-light">
                    <tr class="fs-7 text-uppercase text-muted border-bottom">
                        <th>Date Requested</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody class="fs-7">
                </tbody>
            </table>
        </div>
    </div>

<asset:javascript src="bootstrap-datepicker" asset-defer=""/>
<asset:script type="text/javascript" asset-defer="">
$(function () {
    $('.input-daterange').datepicker({
        format: "dd/mm/yyyy",
        autoclose: true,
        todayBtn: true,
        orientation: "bottom auto",
        todayHighlight: true,
        endDate: "${defaultEndDate}"
    });

    function loadReportData() {
        const reportName = 'user';
        const url = "${createLink(controller: 'report', action: 'getReports')}?reportName=" + reportName;
        $.get({
            url: url,
            dataType: 'json',
            cache: false
        }).done(function(data) {
            updateReportTable(data);
        });
    }

    function updateReportTable(data) {
        var tableData = [];

        $.each(data, function(idx, report) {

            var tableRow = "<tr>";
            tableRow += "<td><span title='Parameters: " + JSON.stringify(report.params) + "'>" + report.dateCreated + "</span></td>";
            if (report.dateCompleted === null || report.dateCompleted === undefined) {
                tableRow += "<td>Pending</td>";
            } else if (report.filepath !== undefined && report.dateArchived === null) {
                tableRow += "<td><a href='" + report.filepath + "'>Download</a></td>";
            } else {
                tableRow += "<td>Archived</td>";
            }

            tableRow += "</tr>";
            tableData.push(tableRow);
        });

        if (data === null || data.length === 0) {
            tableData.push("<tr><td colspan='2'>No reports found.</td></tr>");
        }

        $('#report-table').find('tbody').html(tableData.join(""));
    }

    loadReportData();
    var intervalId = window.setInterval(function(){
        loadReportData();
    }, 60000);
});
</asset:script>
</body>
</html>