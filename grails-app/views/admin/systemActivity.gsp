<%@ page import="au.org.ala.volunteer.DateConstants" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-reporting"/>
    <title><g:message code="admin.user.systemactivity.label" default="System Activity"/></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.13.2/font/bootstrap-icons.min.css">
</head>

<body class="admin">
    <content tag="pageTitle"><g:message code="admin.user.systemactivity.label" default="System Activity"/></content>
    <content tag="adminButtonBar">
        <div class="d-flex gap-2">
            <div class="form-check form-switch d-flex align-items-center me-2">
                <input class="form-check-input me-2" type="checkbox" id="autoRefreshSwitch" checked>
                <label class="form-check-label small text-muted" for="autoRefreshSwitch">Auto-refresh (15s)</label>
            </div>
            <button class="btn btn-primary btn-sm px-3 rounded-3">Refresh Now</button>
        </div>
    </content>

<div class="row">
    <small class="text-muted">
        <span id="liveBadge" class="badge bg-success-subtle text-success border border-success-subtle rounded me-1">Live</span>
        <span id="offlineBadge" class="badge badge-paused border border-orange rounded me-1 d-none">Paused</span>
        Last refreshed <span id="lastRefreshed"></span>
    </small>
</div>

<div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-3 mb-5">
    <!-- Online Users (Total Sessions) -->
    <div class="col">
        <div class="card border-0 shadow-sm rounded-4 h-100">
            <div class="card-body">
                <div class="text-muted small text-uppercase fw-semibold mb-1">Online Users</div>
                <div class="d-flex align-items-baseline justify-content-between gap-2">
                    <h2 class="fw-bold mb-0" id="totalOnlineCount"></h2>
                    <span class="badge badge--green border border-success-subtle rounded" id="totalDeltaBadge">

                    </span>
                </div>
                <div class="text-muted small mt-1" id="totalRateSubtext"></div>
            </div>
        </div>
    </div>

    <!-- Active Users (<15m since last activity) -->
    <div class="col">
        <div class="card border-0 shadow-sm rounded-4 h-100">
            <div class="card-body">
                <div class="text-muted small text-uppercase fw-semibold mb-1">Active (&lt;<span class="idleTimer"></span>m)</div>
                <div class="d-flex align-items-baseline justify-content-between gap-2">
                    <h2 class="fw-bold mb-0" id="activeUsersCount"></h2>
                    <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded" id="activeDeltaBadge">

                    </span>
                </div>
                <div class="text-muted small mt-1" id="activeRateSubtext"></div>
            </div>
        </div>
    </div>

    <!-- Idle Users (>=15m since last activity) -->
    <div class="col">
        <div class="card border-0 shadow-sm rounded-4 h-100">
            <div class="card-body">
                <div class="text-muted small text-uppercase fw-semibold mb-1">Idle (&ge;<span class="idleTimer"></span>m)</div>
                <div class="d-flex align-items-baseline justify-content-between gap-2">
                    <h2 class="fw-bold mb-0 text-secondary" id="idleUsersCount"></h2>
                </div>
                <div class="text-muted small mt-1"></div>
            </div>
        </div>
    </div>

    <!-- Longest Session -->
    <div class="col">
        <div class="card border-0 shadow-sm rounded-4 h-100">
            <div class="card-body">
                <div class="text-muted small text-uppercase fw-semibold mb-1">Longest Session</div>
                <div class="d-flex flex-column align-items-baseline justify-content-between gap-2">
                    <h2 class="fw-bold mb-0" id="longestSessionLength"></h2>
                    <span class="text-muted small" id="longestSessionUserId"></span>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Tier 2: Activity Breakdown Bar (Zero JS/Chart dependencies) -->
<div class="card border-0 shadow-sm rounded-4 mb-4">
    <div class="card-body p-3 px-4">
        <div class="d-flex justify-content-between align-items-center mb-2">
            <span class="small fw-semibold text-dark">Endpoint Traffic Distribution</span>
            <div class="d-flex gap-3 small text-muted">
                <span><i class="bi bi-circle-fill text-primary me-1" style="font-size: 0.6rem;"></i>Transcribe (<span id="transcribePercentage"></span>)</span>
                <span><i class="bi bi-circle-fill text-info me-1" style="font-size: 0.6rem;"></i>Other (<span id="otherPercentage"></span>)</span>
                <span><i class="bi bi-circle-fill text-secondary me-1" style="font-size: 0.6rem;"></i>Stats/Admin (<span id="statsAdminPercentage"></span>)</span>
            </div>
        </div>
        <div class="progress">
            <div class="progress-bar" role="progressbar" id="transcribeProgressBar" style="width: 0" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"></div>
            <div class="progress-bar bg-info" role="progressbar" id="otherProgressBar" style="width: 0" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"></div>
            <div class="progress-bar bg-secondary" role="progressbar" id="statsAdminProgressBar" style="width: 0" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"></div>
        </div>
    </div>
</div>

<!-- Tier 3: Filtered Session Feed -->
<div class="card border-0 shadow-sm rounded-4 overflow-hidden">
    <!-- Filter Toolbar -->
    <div class="card-header bg-white py-3 px-4 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
        <div class="btn-group btn-group-sm" role="group">
            <input type="radio" class="btn-check" name="statusFilter" id="filterAll" checked>
            <label class="btn btn-outline-secondary" for="filterAll">All (<span id="activityAllCount"></span>)</label>

            <input type="radio" class="btn-check" name="statusFilter" id="filterActive">
            <label class="btn btn-outline-secondary" for="filterActive">Active &lt;<span class="idleTimer"></span>m (<span id="activityActiveCount"></span>)</label>

            <input type="radio" class="btn-check" name="statusFilter" id="filterIdle">
            <label class="btn btn-outline-secondary" for="filterIdle">Idle &ge;<span class="idleTimer"></span>m (<span id="activityIdleCount"></span>)</label>
        </div>

        <div style="width: 360px;">
            <cl:searchBox placeholder="Filter by email, IP, or last request..." searchWhat="Users" id="searchBox"/>
        </div>
    </div>

    <!-- Scrollable Compact Rows -->
    <div class="list-group list-group-flush overflow-auto" id="activityList" style="max-height: 620px;">

    </div>

    <template id="activityListItemTemplate">
        <div class="list-group-item px-4 py-3 activity-row" data-user-id="" data-ip="" data-last-request="" data-last-activity="">
            <div class="row align-items-center g-2">
                <!-- User & IP -->
                <div class="col-lg-4">
                    <div class="d-flex align-items-center gap-2 activity-status-indicator">
                        <span class="online bg-success rounded-circle d-inline-block d-none" style="width: 8px; height: 8px;" title="Active now"></span>
                        <span class="idle bg-warning rounded-circle d-inline-block d-none" style="width: 8px; height: 8px;" title="Idle x mins"></span>
                        <span class="fw-semibold text-dark text-truncate activity-user-id"></span>
                    </div>
                    <div class="small text-muted font-monospace ps-3">
                        <span class="activity-ip"></span><a href class="ms-2 activity-ip-lookup" target="_blank" title="Lookup IP address" aria-label="Lookup IP address"><i class="bi bi-hdd-network"></i></a> &bull; <span class="text-dark">ES: <span class="activity-open-es-requests"></span></span>
                    </div>
                </div>

                <!-- Endpoint -->
                <div class="col-lg-5">
                    <span class="badge bg-light text-dark border font-monospace fw-normal text-truncate d-inline-block activity-last-request" style="max-width: 100%;" title="">

                    </span>
                </div>

                <!-- Timestamps -->
                <div class="col-lg-3 text-lg-end small activity-timestamps">
                    <div class="text-success fw-medium activity-active-timestamp d-none">13 seconds ago</div>
                    <div class="text-muted fw-medium activity-idle-timestamp d-none">Active xx mins ago</div>
                    <div class="text-muted">Started <span class="activity-time-started"></span></div>
                </div>
            </div>
        </div>
    </template>
</div>

<asset:script>
    const activityDataUrl = "${createLink(controller: 'admin', action: 'systemActivityData', format: 'json')}";
    const geolocationUrl = "${geolocationSource ? geolocationSource : 'null'}";

    document.addEventListener('DOMContentLoaded', () => {
        const autoRefreshSwitch = document.getElementById('autoRefreshSwitch');
        const refreshButton = document.querySelector('.btn-primary');
        let refreshInterval;

        function fetchActivityData() {
            fetch(activityDataUrl)
                .then(response => response.json())
                .then(data => {
                    // Update the UI with the fetched data
                    document.getElementById('lastRefreshed').textContent = new Date().toLocaleString();
                    let idleTimerElements = document.querySelectorAll('.idleTimer');
                    idleTimerElements.forEach(el => el.textContent = data.idleThresholdMinutes);
                    document.getElementById('totalOnlineCount').textContent = data.totalOnlineUsers;
                    document.getElementById('activityAllCount').textContent = data.totalOnlineUsers;
                    document.getElementById('activityActiveCount').textContent = data.activeUsersCount;
                    document.getElementById('activityIdleCount').textContent = data.idleUsersCount;
                    document.getElementById('activeUsersCount').textContent = data.activeUsersCount;
                    document.getElementById('idleUsersCount').textContent = data.idleUsersCount;
                    document.getElementById('longestSessionLength').textContent = calculateSessionLength(data.longestSession.timeFirstActivity, data.longestSession.timeLastActivity);
                    document.getElementById('longestSessionUserId').textContent = data.longestSession.userId;

                    // Progress bar percentages
                    const totalSessions = data.totalOnlineUsers || 1; // Avoid division by zero
                    const transcribePercentage = ((data.totalTranscribersOnline || 0) / totalSessions * 100).toFixed(1);
                    const otherPercentage = ((data.totalOnlineUsers - (data.totalTranscribersOnline + data.totalAdminsOnline) || 0) / totalSessions * 100).toFixed(1);
                    const statsAdminPercentage = ((data.totalAdminsOnline || 0) / totalSessions * 100).toFixed(1);
                    document.getElementById('transcribePercentage').textContent = transcribePercentage + "%";
                    document.getElementById('otherPercentage').textContent = otherPercentage + "%";
                    document.getElementById('statsAdminPercentage').textContent = statsAdminPercentage + "%";
                    document.getElementById('transcribeProgressBar').style.width = transcribePercentage + "%";
                    document.getElementById('otherProgressBar').style.width = otherPercentage + "%";
                    document.getElementById('statsAdminProgressBar').style.width = statsAdminPercentage + "%";

                    const roc = data.rateOfChange || {};
                    applyDeltaBadge(
                        document.getElementById('totalDeltaBadge'),
                        document.getElementById('totalRateSubtext'),
                        roc.total,
                        roc.windowMinutes
                    );
                    applyDeltaBadge(
                        document.getElementById('activeDeltaBadge'),
                        document.getElementById('activeRateSubtext'),
                        roc.active,
                        roc.windowMinutes
                    );

                    refreshActivityTable(data.activities);
                })
                .catch(error => console.error('Error fetching activity data:', error));
        }

        function refreshActivityTable(data) {
            const template = document.getElementById('activityListItemTemplate');
            const listContainer = document.getElementById('activityList');
            listContainer.innerHTML = ''; // Clear existing items
            data.forEach(activity => {
                const clone = template.content.cloneNode(true);
                clone.querySelector('.activity-row').setAttribute('data-user-id', activity.userId);
                clone.querySelector('.activity-row').setAttribute('data-ip', activity.ip);
                clone.querySelector('.activity-row').setAttribute('data-last-request', activity.lastRequest);
                clone.querySelector('.activity-row').setAttribute('data-last-activity', activity.timeLastActivity);
                clone.querySelector('.activity-user-id').textContent = activity.userId;
                clone.querySelector('.activity-ip').textContent = activity.ip;
                clone.querySelector('.activity-ip-lookup').href = geolocationUrl ? geolocationUrl.replace('{ip}', activity.ip) : '#';
                clone.querySelector('.activity-open-es-requests').textContent = activity.openESRequests;
                clone.querySelector('.activity-last-request').textContent = activity.lastRequest;
                clone.querySelector('.activity-active-timestamp').textContent = activity.isIdle ? '' : activity.idleMinutes + ' mins ago';
                clone.querySelector('.activity-idle-timestamp').textContent = activity.isIdle ? 'Active ' + activity.idleMinutes + ' mins ago' : '';
                clone.querySelector('.activity-active-timestamp').classList.toggle('d-none', activity.isIdle);
                clone.querySelector('.activity-idle-timestamp').classList.toggle('d-none', !activity.isIdle);
                if (activity.isIdle) {
                    clone.querySelector('.activity-status-indicator .idle').classList.remove('d-none');
                    clone.querySelector('.activity-status-indicator .online').classList.add('d-none');
                } else {
                    clone.querySelector('.activity-status-indicator .online').classList.remove('d-none');
                    clone.querySelector('.activity-status-indicator .idle').classList.add('d-none');
                }
                clone.querySelector('.activity-time-started').textContent = new Date(activity.timeFirstActivity).toLocaleTimeString();
                listContainer.appendChild(clone);
            });
        }

        function calculateSessionLength(startTime, endTime) {
            const start = new Date(startTime);
            const end = new Date(endTime);
            const diffMs = end - start;
            const diffMins = Math.floor(diffMs / 60000);
            const hours = Math.floor(diffMins / 60);
            const minutes = diffMins % 60;
            return hours + 'h ' + minutes + 'm';
        }

        function formatSigned(num, decimals = 0) {
            if (num === null || num === undefined || Number.isNaN(Number(num))) return null;
            const val = Number(num);
            const formatted = decimals > 0 ? val.toFixed(decimals) : String(val);
            return val > 0 ? '+' + formatted : formatted;
        }

        function applyDeltaBadge(badgeEl, subtextEl, metricObj, windowMinutes) {
            if (!metricObj || metricObj.delta === null || metricObj.delta === undefined) {
                badgeEl.className = 'badge bg-light text-muted border rounded';
                badgeEl.textContent = 'Collecting…';
                if (subtextEl) subtextEl.textContent = 'Window: ' + (windowMinutes ?? 15) + 'm';
                return;
            }

            const delta = Number(metricObj.delta);
            const signDelta = formatSigned(delta, 0);
            const winLabel = (metricObj.windowMinutes ?? 15) + 'm';
            badgeEl.textContent = signDelta + ' last ' + winLabel;

            if (delta > 0) {
                badgeEl.className = 'badge bg-success-subtle text-success border border-success-subtle rounded';
            } else if (delta < 0) {
                badgeEl.className = 'badge bg-danger-subtle text-danger border border-danger-subtle rounded';
            } else {
                badgeEl.className = 'badge bg-secondary-subtle text-secondary border border-secondary-subtle rounded';
            }

            if (subtextEl && metricObj.perMinute !== null && metricObj.perMinute !== undefined) {
                const rateStr = formatSigned(metricObj.perMinute, 2);
                subtextEl.textContent = rateStr + '/min (from ' + metricObj.baseline + ')';
            }
        }

        function toggleLiveOfflineBadge(isLive) {
            const liveBadge = document.getElementById('liveBadge');
            const offlineBadge = document.getElementById('offlineBadge');
            if (isLive) {
                liveBadge.classList.remove('d-none');
                offlineBadge.classList.add('d-none');
            } else {
                liveBadge.classList.add('d-none');
                offlineBadge.classList.remove('d-none');
            }
        }

        function startAutoRefresh() {
            refreshInterval = setInterval(fetchActivityData, 15000);
            toggleLiveOfflineBadge(true);
        }

        function stopAutoRefresh() {
            clearInterval(refreshInterval);
            toggleLiveOfflineBadge(false);
        }

        autoRefreshSwitch.addEventListener('change', () => {
            if (autoRefreshSwitch.checked) {
                startAutoRefresh();
            } else {
                stopAutoRefresh();
            }
        });

        refreshButton.addEventListener('click', fetchActivityData);

        const searchBox = document.getElementById('searchBox');
        const statusFilters = document.getElementsByName('statusFilter');

        // Filter on selected status radio button change
        statusFilters.forEach(radio => {
            radio.addEventListener('change', () => {
                searchBox.dispatchEvent(new Event('input')); // Trigger the search filter to reapply
            });
        });

        searchBox.addEventListener('input', () => {
            const filterText = searchBox.value.toLowerCase();
            const selectedStatus = Array.from(statusFilters).find(radio => radio.checked)?.id || 'filterAll';
            const rows = document.querySelectorAll('.activity-row');
            rows.forEach(row => {
                const userId = row.getAttribute('data-user-id').toLowerCase();
                const ip = row.getAttribute('data-ip').toLowerCase();
                const lastRequest = row.getAttribute('data-last-request').toLowerCase();
                const lastActivity = new Date(row.getAttribute('data-last-activity'));
                const now = new Date();
                const idleThresholdMinutes = parseInt(document.querySelector('.idleTimer').textContent, 10) || 15;
                const isIdle = (now - lastActivity) / 60000 >= idleThresholdMinutes;
                let matchesStatus = true;
                if (selectedStatus === 'filterActive') {
                    matchesStatus = !isIdle;
                } else if (selectedStatus === 'filterIdle') {
                    matchesStatus = isIdle;
                }
                const matchesSearch = userId.includes(filterText) || ip.includes(filterText) || lastRequest.includes(filterText);
                row.style.display = (matchesStatus && matchesSearch) ? '' : 'none';
            });
        });

        // Initial fetch and start auto-refresh
        fetchActivityData();
        startAutoRefresh();
    });

</asset:script>

</body>
</html>