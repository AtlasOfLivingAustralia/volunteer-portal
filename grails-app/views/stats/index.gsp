<<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/html">
<head>
    <title><cl:pageTitle title="Admin Stats" /></title>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <asset:stylesheet src="admin-stats.css" />
    <asset:stylesheet src="bootstrap-datepicker.css"/>
    <script src="https://www.gstatic.com/charts/loader.js"></script>

</head>

<body class="admin" data-ng-app="statApp">

<cl:headerContent title="Statistics" selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin', action: 'index'), label: "Administration"]
        ]
    %>
</cl:headerContent>

<cl:ifAdmin>
    <div class="container">
        <div class="row mt-4">
            <p class="lead">Statistics for transcriptions and validations for <cl:ifNotSiteAdmin>your Institution(s)</cl:ifNotSiteAdmin><cl:ifSiteAdmin>DigiVol</cl:ifSiteAdmin>.</p>
        </div>
    </div>
</cl:ifAdmin>

<section id="admin-stats" class="in-body">

    <div ng-controller="StatsCtrl as statsCtrl" ng-cloak>
        <div ng-controller="StatsCtrl as statsCtrl" ng-cloak>
            <div class="container mt-5">
                <ul class="nav nav-tabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button type="button"
                            class="nav-link"
                            ng-class="{active: statsCtrl.activeTab === 'date'}"
                            ng-click="statsCtrl.activeTab = 'date'">
                        Reports By Date
                    </button>
                </li>

                <cl:ifSiteAdmin>
                    <li class="nav-item" role="presentation">
                        <button type="button"
                                class="nav-link"
                                ng-class="{active: statsCtrl.activeTab === 'month'}"
                                ng-click="statsCtrl.loadMonthlyStats(); statsCtrl.activeTab = 'month'">
                            Reports by Month
                        </button>
                    </li>

                    <li class="nav-item" role="presentation">
                        <button type="button"
                                class="nav-link"
                                ng-class="{active: statsCtrl.activeTab === 'institution'}"
                                ng-click="statsCtrl.activeTab = 'institution'">
                            Reports by Institution
                        </button>
                    </li>
                </cl:ifSiteAdmin>

                <li class="nav-item" role="presentation">
                    <button type="button"
                            class="nav-link"
                            ng-class="{active: statsCtrl.activeTab === 'downloads'}"
                            ng-click="statsCtrl.activeTab = 'downloads'">
                        Downloads
                    </button>
                </li>
            </ul>
            </div>

            <div class="tab-content-bg">
                <div class="container tab-content">
                <div class="tab-pane fade"
                     ng-class="{active: statsCtrl.activeTab === 'date', show: statsCtrl.activeTab === 'date'}">
                    <div class="row">
                        <div class="col-md-12">
                            <date-range start-date="statsCtrl.startDate"
                                        end-date="statsCtrl.endDate"
                                        institution-id="statsCtrl.institutionId"
                                        on-dates-confirmed="statsCtrl.setDateRange()"></date-range>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4">
                            <div class="card">
                                <div class="card-header"><h4>DigiVol Volunteers</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingVolunteerData"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingVolunteerData">
                                        <table class="table table-sm table-borderless" width="100%">
                                            <tr data-ng-if="statsCtrl.showInstitutionCounts">
                                                <td><b>New Volunteers<cl:ifNotSiteAdmin> for this Institution</cl:ifNotSiteAdmin>*:</b></td>
                                                <td class="text-end">{{ statsCtrl.newVolunteers }}</td>
                                            </tr>
                                            <tr>
                                                <td><b>Total New Volunteers for DigiVol*:</b></td>
                                                <td class="text-end">{{ statsCtrl.cachedNewVolunteers }}</td>
                                            </tr>
                                            <tr data-ng-if="statsCtrl.showInstitutionCounts">
                                                <td><b>Total Volunteers<cl:ifNotSiteAdmin> for this Institution</cl:ifNotSiteAdmin></b>*:</td>
                                                <td class="text-end">{{ statsCtrl.totalVolunteers }}</td>
                                            </tr>
                                            <tr>
                                                <td><b>Total DigiVol Volunteers:</b></td>
                                                <td class="text-end">{{ statsCtrl.cachedTotalVolunteers }}</td>
                                            </tr>
                                        </table>
                                        <p>* Volunteers with a volunteer score.</p>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <div class="card">
                                <div class="card-header"><h4>Historical Honourboard</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingHonourBoard"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingHonourBoard">
                                        <div tablechart data="statsCtrl.getHistoricalHonourBoard()" title="" width="100%" height="100%" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.historicalHonourBoard, 'historicalHonourBoard')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <div class="card">
                                <div class="card-header"><h4>Active Transcribers</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingActiveTranscribers"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingActiveTranscribers">
                                        <div tablechart data="statsCtrl.getActiveTranscribers()" title="" width="100%" height="100%" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.activeTranscribers, 'activeTranscribers')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header"><h4>Transcriptions By Day</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingTranscriptionsByDay"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingTranscriptionsByDay">
                                        <div barchart data="statsCtrl.getTranscriptionsByDay()" title="" width="100%" height="350" yaxis="Transcriptions count"
                                             xaxis="Day" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.transcriptionsByDay, 'transcriptionsByDay')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header"><h4>Validations By Day</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingValidationsByDay"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingValidationsByDay">
                                        <div barchart data="statsCtrl.getValidationsByDay()" title="" width="100%" height="350" yaxis="Validations count"
                                             xaxis="Day" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.validationsByDay, 'validationsByDay')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header"><h4>Transcriptions By Volunteer And Expedition</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingTranscriptionsByVolunteerProject"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingTranscriptionsByVolunteerProject">
                                        <div tablechart data="statsCtrl.getTranscriptionsByVolunteerAndProject()" title="" width="100%" height="100%" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.transcriptionsByVolunteerAndProject, 'transcriptionsByVolunteerAndProject')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header"><h4>Hourly Contributions</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingHourlyContributions"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingHourlyContributions">
                                        <div linechart data="statsCtrl.getHourlyContributions()" title="" width="100%" height="350" xaxis="Hour"
                                             yaxis="Contributions" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.hourlyContributions, 'hourlyContributions')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header"><h4>Average Transcription Time by Expedition Type</h4></div>
                                <div class="card-body">
                                    <span data-ng-if="statsCtrl.loadingTimeByProjectType"><cl:spinner/></span>
                                    <span data-ng-if="!statsCtrl.loadingTimeByProjectType">
                                        <div barchart data="statsCtrl.getTranscriptionTimeByProjectType()" title="" width="100%" height="350" xaxis="Project Type"
                                             yaxis="Transcription Time (sec)" searchdate="{{statsCtrl.searchDate}}" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.transcriptionTimeByProjectType, 'transcriptionTimeByProjectType')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>
                    <button class="btn btn-sm btn-outline-secondary float-end" onclick="window.scrollTo({ top: 0, behavior: 'smooth' });"><i class="bi bi-arrow-up" aria-hidden="true"></i> Return to top</button>
                </div>

                <cl:ifSiteAdmin>
                    <div class="tab-pane fade"
                         ng-class="{active: statsCtrl.activeTab === 'month', show: statsCtrl.activeTab === 'month'}">
                        <div class="row">
                            <div class="col-md-12">
                                <div class="card">
                                    <div class="card-header"><h4>Transcriptions By Month</h4></div>
                                    <div class="card-body">
                                        <div id="transcriptionsByMonth">
                                            <div ng-show="statsCtrl.transcriptionsByMonth.loaded" google-chart chart="statsCtrl.transcriptionsByMonth" style="height: 400px; width: 100%"></div>
                                            <div ng-show="!statsCtrl.transcriptionsByMonth.loaded"><cl:spinner /></div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-12">
                                <div class="card">
                                    <div class="card-header"><h4>Validations By Month</h4></div>
                                    <div class="card-body">
                                        <div id="validationsByMonth">
                                            <div ng-show="statsCtrl.validationsByMonth.loaded" google-chart chart="statsCtrl.validationsByMonth" style="height: 400px; width: 100%"></div>
                                            <div ng-show="!statsCtrl.validationsByMonth.loaded"><cl:spinner /></div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="tab-pane fade"
                         ng-class="{active: statsCtrl.activeTab === 'institution', show: statsCtrl.activeTab === 'institution'}">
                        <div class="row">
                            <div class="col-md-12">
                                <div class="card">
                                    <div class="card-header"><h4>Transcriptions By Institution</h4></div>
                                    <div class="card-body">
                                        <div tablechart data="statsCtrl.getTranscriptionsByInstitution()" title="" width="100%" height="100%" xaxis="Institution"
                                             yaxis="Number of Transcriptions" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.transcriptionsByInstitution, 'transcriptionsByInstitution')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-12">
                                <div class="card">
                                    <div class="card-header"><h4>Validations By Institution</h4></div>
                                    <div class="card-body">
                                        <div tablechart data="statsCtrl.getValidationsByInstitution()" title="" width="100%" height="100%" xaxis="Institution"
                                             yaxis="Number of Validations" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.validationsByInstitution, 'validationsByInstitution')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-12">
                                <div class="card">
                                    <div class="card-header"><h4>Transcriptions By Institution By Month</h4></div>
                                    <div class="card-body">
                                        <div tablechart data="statsCtrl.getTranscriptionsByInstitutionByMonth()" title="" width="100%" height="100%" xaxis="Institution"
                                             yaxis="Month" class="pb-1"></div>
                                        <button type="button" class="btn btn-secondary btn-sm" ng-click="statsCtrl.exportToCSV(statsCtrl.transcriptionsByInstitutionByMonth, 'transcriptionsByInstitutionByMonth')">
                                            <span class="bi bi-download" aria-hidden="true"></span> Download
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </cl:ifSiteAdmin>

                <div class="tab-pane fade"
                     ng-class="{active: statsCtrl.activeTab === 'downloads', show: statsCtrl.activeTab === 'downloads'}">
                    <div class="row">
                        <div class="col-md-12">
                            <div class="card">
                                <div class="card-header"><h4>Institution Data Downloads</h4></div>
                                <div class="card-body">
                                    <p>Below is a list of the Institutions you have been assigned Institution Admin. Clicking on a link will download a CSV
                                    of all task data for that institution.<br />
                                        Data includes:
                                    <ul>
                                        <li>Institution ID and name</li>
                                        <li>Project ID and name</li>
                                        <li>Task ID, external URL, validation status, transcriber and validator ID</li>
                                        <li>Date of transcription and validation</li>
                                    </ul></p>
                                    <b>Institutions</b><br />
                                    <div class="overflow-auto" style="max-height: 550px;">
                                        <ul class="list-group list-group-flush">
                                            <g:each in="${institutionList}" var="institution">
                                                <li class="list-group-item" style="font-size: 0.9em;"><g:link action="institutionStatsDownload" id="${institution.id}">${institution.name}</g:link><br /></li>
                                            </g:each>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            </div>
        </div>
    </div>
</section>
<script type="text/ng-template" id="dateRange.html">
<div class="row g-3 align-items-end">
    <div class="col-auto">
        <label class="form-label fw-semibold" for="fromDate">From:</label>
        <div class="input-group">
            <input type="text" id="fromDate" class="form-control" uib-datepicker-popup="{{$ctrl.format}}" name="fromDate" ng-model="$ctrl.startDate" is-open="$ctrl.fromDatePopupOpened" />
            <button type="button" class="btn btn-outline-secondary" ng-click="$ctrl.fromDatePopupOpened = true">
                <i class="bi bi-calendar3" aria-hidden="true"></i>
                <span class="visually-hidden">Choose start date</span>
            </button>
        </div>
    </div>

    <div class="col-auto">
        <label class="form-label fw-semibold" for="toDate">To:</label>
        <div class="input-group">
            <input type="text" id="toDate" class="form-control" uib-datepicker-popup="{{$ctrl.format}}" name="toDate" ng-model="$ctrl.endDate" is-open="$ctrl.toDatePopupOpened" />
            <button type="button" class="btn btn-outline-secondary" ng-click="$ctrl.toDatePopupOpened = true">
                <i class="bi bi-calendar3" aria-hidden="true"></i>
                <span class="visually-hidden">Choose end date</span>
            </button>
        </div>
    </div>

    <div class="col-auto">
        <label class="form-label fw-semibold" for="institutionId">Institution:</label>
        <select name="institutionId" id="institutionId" class="form-select" ng-model="$ctrl.institutionId">
            <option value="0">- All Institutions -</option>
            <g:each in="${institutionList}" var="institution">
                <option value="${institution.id}"
                        <g:if test="${params?.institutionId == institution.id}">selected</g:if>
                >${institution.name}</option>
            </g:each>
        </select>
    </div>

    <div class="col-auto">
        <button type="button" class="search btn btn-sm btn-secondary" ng-click="$ctrl.confirm()">Search</button>
    </div>
</div>
</script>
<g:render template="/common/angularBootstrapTabSet" />
<asset:javascript src="livestamp" asset-defer=""/>
<asset:script type="text/javascript">
    google.charts.load('current', {packages: ['corechart', 'table', 'bar']});
</asset:script>
<asset:javascript src="admin-stats" asset-defer=""/>
<asset:script type="text/javascript">
    adminStats({
        volunteerStatsURL: "${createLink(controller: 'stats', action: 'volunteerStats')}",
        activeTranscribersURL: "${createLink(controller: 'stats', action: 'activeTranscribers')}",
        transcriptionsByVolunteerProject: "${createLink(controller: 'stats', action: 'transcriptionsByVolunteerAndProject')}",
        transcriptionsByDay: "${createLink(controller: 'stats', action: 'transcriptionsByDay')}",
        validationsByDay: "${createLink(controller: 'stats', action: 'validationsByDay')}",
        transcriptionTimeByProjectType: "${createLink(controller: 'stats', action: 'transcriptionTimeByProjectType')}",
        transcriptionsByInstitution: "${createLink(controller: 'stats', action: 'transcriptionsByInstitution')}",
        transcriptionsByInstitutionByMonth: "${createLink(controller: 'stats', action: 'transcriptionsByInstitutionByMonth')}",
        validationsByInstitution: "${createLink(controller: 'stats', action: 'validationsByInstitution')}",
        hourlyContributions: "${createLink(controller: 'stats', action: 'hourlyContributions')}",
        historicalHonourBoard: "${createLink(controller: 'stats', action: 'historicalHonourBoard')}",
        transcriptionsByMonth: "${createLink(controller: 'ajax', action: 'statsTranscriptionsByMonth')}",
        validationsByMonth: "${createLink(controller: 'ajax', action: 'statsValidationsByMonth')}",
        exportCSVReport: "${createLink(controller: 'stats', action: 'exportCSVReport')}"
    });
</asset:script>
</body>
</html>