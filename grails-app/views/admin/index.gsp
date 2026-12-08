<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <content tag="pageType">admin-portal</content>
    <g:set var="entityName" value="${message(code: 'user.label')}"/>
    <title><cl:pageTitle title="${g.message(code:"admin.label", default:"Administration")}" /></title>
</head>

<body class="admin-portal">

<cl:headerContent title="${message(code: 'default.admin.label', default: 'Administration')}" selectedNavItem="bvpadmin" hideTitle="${true}">
    <!-- Header & Quick Actions -->
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3 border-bottom">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.application.name')} ${message(code: 'default.admin.label', default: 'Administration')}</h1>
            <p class="text-body-secondary mb-0">Manage expeditions, transcription schemas, volunteers, and system configuration.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <a href="${createLink(controller: 'project', action: 'create')}" class="btn btn-primary me-0">
                <i class="bi bi-plus-lg me-1"></i> New Expedition
            </a>
            <a href="${createLink(controller: 'institutionMessage', action: 'create')}" class="btn btn-outline-primary">
                <i class="bi bi-envelope me-1"></i> Send Message
            </a>
            <a href="${createLink(controller: 'report', action: 'index')}" class="btn btn-outline-secondary">
                <i class="bi bi-bar-chart me-1"></i> Reports
            </a>
        </div>
    </div>
</cl:headerContent>

<main>
    <div class="container">
        <!-- Instant Filter Bar -->
        <div class="row mb-4 justify-content-between g-2">
            <div class="col-md-6 col-lg-4">
                <div class="input-group">
                    <span class="input-group-text bg-body"><i class="bi bi-search"></i></span>
                    <input type="search" id="adminToolFilter" class="form-control" placeholder="Filter tools (e.g. cache, S3, picklists, roles)..." aria-label="Filter admin tools">
                </div>
            </div>

            <cl:ifSiteAdmin>
                <!-- Live Online Users Status Strip -->
                <div class="col-12 col-sm-6 col-xl-4">
                    <div class="card shadow-sm h-100 position-relative">
                        <div class="card-body py-3 px-3 d-flex align-items-center justify-content-between gap-3">
                            <div class="d-flex align-items-center gap-3">
                                <div class="rounded-3 bg-success-subtle text-success d-flex align-items-center justify-content-center"
                                     style="width: 44px; height: 44px; flex-shrink: 0;">
                                    <i class="bi bi-activity fs-5"></i>
                                </div>
                                <div>
                                    <div class="small text-body-secondary fw-medium">Online Users</div>
                                    <div class="d-flex align-items-baseline gap-2">
                                        <span id="onlineUsersCount"
                                              class="fs-4 fw-bold text-body"
                                              style="font-variant-numeric: tabular-nums;">
                                            ${onlineUserCount ?: '--'}
                                        </span>
                                        <span id="onlineUsersDelta" class="badge rounded-pill text-bg-light border text-body-secondary small">
                                            Live
                                        </span>
                                    </div>
                                    <div id="onlineUsersMeta" class="small text-body-secondary">
                                        View real-time sessions &amp; activity
                                    </div>
                                </div>
                            </div>

                            <a href="${createLink(controller: 'admin', action: 'systemActivity')}"
                               class="stretched-link text-body-secondary"
                               aria-label="View system activity and online user sessions">
                                <i class="bi bi-arrow-right fs-5"></i>
                            </a>
                        </div>
                    </div>
                </div>
            </cl:ifSiteAdmin>
        </div>

        <!-- Categorized Portal Grid -->
        <div class="row row-cols-1 row-cols-md-2 row-cols-xl-3 g-4" id="adminPortalGrid">

            <!-- 1. Expeditions & Content -->
            <div class="col admin-category-col">
                <div class="card h-100 shadow-sm">
                    <div class="card-header bg-body-tertiary fw-semibold d-flex align-items-center">
                        <i class="bi bi-compass text-primary me-2"></i> Expeditions &amp; Content
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="${createLink(controller: 'project', action: 'manage')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold text-primary">Expeditions</span>
                                <span id="activeProjectCount" class="badge badge--primary">--</span>
                            </div>
                            <small class="text-body-secondary d-block">Download images, remove from server, clone, and edit expeditions.</small>
                        </a>
                        <a href="${createLink(controller: 'project', action: 'create')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="fw-semibold text-primary">Create New Expedition</div>
                            <small class="text-body-secondary d-block">Set up and launch a new DigiVol expedition.</small>
                        </a>
                        <cl:ifSiteAdmin>
                            <a href="${createLink(controller: 'task', action: 'manageProjectTaskUploads')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Task Uploads</div>
                                <small class="text-body-secondary d-block">Manage task image uploads to DigiVol.</small>
                            </a>
                        </cl:ifSiteAdmin>
                        <a href="${createLink(controller: 'tutorials', action: 'manage')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="fw-semibold text-primary">Tutorials</div>
                            <small class="text-body-secondary d-block">Manage tutorials for expeditions.</small>
                        </a>
                        <cl:ifSiteAdmin>
                            <a href="${createLink(controller: 'label', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Tags</div>
                                <small class="text-body-secondary d-block">Manage expedition tags.</small>
                            </a>
                        </cl:ifSiteAdmin>
                    </div>
                </div>
            </div>

            <!-- 2. Data Schema & Validation -->
            <div class="col admin-category-col">
                <div class="card h-100 shadow-sm">
                    <div class="card-header bg-body-tertiary fw-semibold d-flex align-items-center">
                        <i class="bi bi-ui-checks-grid text-primary me-2"></i> Data Schema &amp; Validation
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="${createLink(controller: 'template', action: 'list')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="d-flex justify-content-between align-items-center">
                                <div class="fw-semibold text-primary">Templates</div>
                                <span id="templateCount" class="badge badge--primary">--</span>
                            </div>
                            <small class="text-body-secondary d-block">Manage expedition templates and their fields.</small>
                        </a>
                        <a href="${createLink(controller: 'picklist', action: 'manage')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="fw-semibold text-primary">Picklists</div>
                            <small class="text-body-secondary d-block">Modify values held in transcription picklists.</small>
                        </a>
                        <cl:ifSiteAdmin>
                            <a href="${createLink(controller: 'validationRule', action: 'list')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Validation Rules</div>
                                <small class="text-body-secondary d-block">Manage transcription field validation rules.</small>
                            </a>
                        </cl:ifSiteAdmin>
                    </div>
                </div>
            </div>

            <!-- 3. Institutions & Users -->
            <div class="col admin-category-col">
                <div class="card h-100 shadow-sm">
                    <div class="card-header bg-body-tertiary fw-semibold d-flex align-items-center">
                        <i class="bi bi-people text-primary me-2"></i> Institutions &amp; Users
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="${createLink(controller: 'institutionAdmin', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="d-flex justify-content-between align-items-center">
                                <div class="fw-semibold text-primary">Institutions</div>
                                <span id="institutionCount" class="badge badge--primary">--</span>
                            </div>
                            <small class="text-body-secondary d-block">Manage participating institutions.</small>
                        </a>
                        <cl:ifNotSiteAdmin>
                            <a href="${createLink(controller: 'institutionAdmin', action: 'apply')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Apply for a new Institution</div>
                                <small class="text-body-secondary d-block">Need another DigiVol Institution? Submit an application for an additional Institution.</small>
                            </a>
                        </cl:ifNotSiteAdmin>
                        <cl:ifSiteAdmin>
                            <a href="${createLink(controller: 'institutionAdmin', action: 'apply')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Institution Application Form</div>
                                <small class="text-body-secondary d-block">Public application form for institutions.</small>
                            </a>
                            <a href="${createLink(controller: 'admin', action: 'manageInstitutionAdmins')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Institution Admins</div>
                                <small class="text-body-secondary d-block">Assign and manage institution administrators.</small>
                            </a>
                            <a href="${createLink(controller: 'user', action: 'adminList')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div class="fw-semibold text-primary">Users</div>
                                    <span id="userCount" class="badge badge--primary">--</span>
                                </div>
                                <small class="text-body-secondary d-block">Browse and manage all user accounts on DigiVol.</small>
                            </a>
                            <a href="${createLink(controller: 'admin', action: 'manageUserRoles')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">User Roles</div>
                                <small class="text-body-secondary d-block">Manage user roles, such as validators and forum moderators.</small>
                            </a>
                        </cl:ifSiteAdmin>
                    </div>
                </div>
            </div>

            <!-- 4. Community & Engagement -->
            <div class="col admin-category-col">
                <div class="card h-100 shadow-sm">
                    <div class="card-header bg-body-tertiary fw-semibold d-flex align-items-center">
                        <i class="bi bi-award text-primary me-2"></i> Community &amp; Engagement
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="${createLink(controller: 'institutionMessage', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="fw-semibold text-primary">Institution Messages</div>
                            <small class="text-body-secondary d-block">Create and send messages to institution and expedition volunteers.</small>
                        </a>
                        <cl:ifSiteAdmin>
                            <a href="${createLink(controller: 'user', action: 'listOptOut')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Users Opted-Out</div>
                                <small class="text-body-secondary d-block">View users who opted out of institution messages.</small>
                            </a>
                            <a href="${createLink(controller: 'achievementDescription', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div class="fw-semibold text-primary">Achievement Badges</div>
                                    <span id="achievementCount" class="badge badge--primary">--</span>
                                </div>
                                <small class="text-body-secondary d-block">Manage volunteer achievement badges.</small>
                            </a>
                            <a href="${createLink(controller: 'leaderBoardAdmin', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">Honour Board</div>
                                <small class="text-body-secondary d-block">Configure the appearance of the Honour Board.</small>
                            </a>
                        </cl:ifSiteAdmin>
                    </div>
                </div>
            </div>

            <cl:ifSiteAdmin>
            <!-- 5. Site Appearance & News -->
            <div class="col admin-category-col">
                <div class="card h-100 shadow-sm">
                    <div class="card-header bg-body-tertiary fw-semibold d-flex align-items-center">
                        <i class="bi bi-layout-text-window-reverse text-primary me-2"></i> Site Appearance &amp; News
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="${createLink(controller: 'frontPage', action: 'edit')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="fw-semibold text-primary">Front Page Config</div>
                            <small class="text-body-secondary d-block">Configure the layout and appearance of the front page.</small>
                        </a>
                        <a href="${createLink(controller: 'newsItem', action: 'manage')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="d-flex justify-content-between align-items-center">
                                <div class="fw-semibold text-primary">News Items</div>
                                <span id="newsItemCount" class="badge badge--primary">--</span>
                            </div>
                            <small class="text-body-secondary d-block">Create and manage site-wide news items.</small>
                        </a>
                        <a href="${createLink(controller: 'landingPageAdmin', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="d-flex justify-content-between align-items-center">
                                <div class="fw-semibold text-primary">Custom Landing Pages</div>
                                <span id="customLandingPageCount" class="badge badge--primary">--</span>
                            </div>
                            <small class="text-body-secondary d-block">Configure custom campaign or institutional landing pages.</small>
                        </a>
                    </div>
                </div>
            </div>
            </cl:ifSiteAdmin>

            <!-- 6. Analytics & System Operations -->
            <div class="col admin-category-col">
                <div class="card h-100 shadow-sm border-warning-subtle">
                    <div class="card-header bg-warning-subtle text-warning-emphasis fw-semibold d-flex align-items-center">
                        <i class="bi bi-gear-wide-connected me-2"></i> Analytics &amp; System Operations
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="${createLink(controller: 'report', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="fw-semibold text-primary">DigiVol Reporting</div>
                            <small class="text-body-secondary d-block">Run and export administrative reports.</small>
                        </a>
                        <a href="${createLink(controller: 'stats', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold text-primary">Stats</span>
                            </div>
                            <small class="text-body-secondary d-block">Various platform statistics.</small>
                        </a>
                        <cl:ifSiteAdmin>
                            <a href="${createLink(controller: 'admin', action: 'tools')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="fw-semibold text-primary">System Tools</div>
                                <small class="text-body-secondary d-block">Mapping, Bulk user update, Index Cache, Search query testing, AWS S3 config test.</small>
                            </a>
                            <a href="${createLink(controller: 'setting', action: 'index')}" class="list-group-item list-group-item-action admin-tool-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <span class="fw-semibold text-danger">Advanced Settings</span>
                                </div>
                                <small class="text-body-secondary d-block">Core application settings and overrides.</small>
                            </a>
                        </cl:ifSiteAdmin>
                    </div>
                </div>
            </div>

        </div>
        <!-- Build & Version Footer Row -->
        <footer class="bg-body border-top py-2 px-4 mt-3">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-center gap-2 small text-body-secondary">
                <div class="d-flex flex-wrap align-items-center gap-2">
                    <span class="fw-semibold text-body">Version <g:meta name="info.app.version" /></span>
                    <span>built <cl:buildDate/></span>
                    <span class="badge text-bg-success text-uppercase">${grails.util.Environment.current}</span>
                    <a href="https://github.com/AtlasOfLivingAustralia/volunteer-portal/commit/${g.meta(name: 'info.git.commit')}" class="text-decoration-none">
                        <span class="font-monospace user-select-all" title="Git commit SHA">
                            sha: <span class="d-none d-sm-inline"><g:meta name="info.git.commit" /></span><span class="d-inline d-sm-none">${g.meta(name: 'info.git.commit').substring(0, 8)}</span>
                        </span>
                    </a>
                </div>
                <div>
                    <a href="${createLink(controller: 'admin', action: 'tools')}" class="text-decoration-none text-body-secondary">System Tools</a>
                </div>
            </div>
        </footer>

    </div>
</main>



<asset:script>

    const endpoint = "${createLink(controller: 'admin', action: 'systemActivityData', format: 'json')}";
    const adminInfoUrl = "${createLink(controller: 'admin', action: 'getAdminInfoByKey', format: 'json')}";

    document.getElementById('adminToolFilter').addEventListener('input', function (e) {
        const query = e.target.value.toLowerCase().trim();
        document.querySelectorAll('.admin-category-col').forEach(col => {
            let visibleItems = 0;
            col.querySelectorAll('.admin-tool-item').forEach(item => {
                const match = item.textContent.toLowerCase().includes(query);
                item.classList.toggle('d-none', !match);
                if (match) visibleItems++;
            });
            col.classList.toggle('d-none', visibleItems === 0);
        });
    });

    document.addEventListener('DOMContentLoaded', () => {
        pollOnlineUsers();
        getAdminInfoByKey('institutionCount', 'institutionCount');
        getAdminInfoByKey('activeProjectCount', 'activeProjectCount');
        getAdminInfoByKey('templateCount', 'templateCount');
        <cl:ifSiteAdmin>
        getAdminInfoByKey('userCount', 'userCount');
        getAdminInfoByKey('customLandingPageCount', 'customLandingPageCount');
        getAdminInfoByKey('achievementCount', 'achievementCount');
        getAdminInfoByKey('newsItemCount', 'newsItemCount');
        </cl:ifSiteAdmin>
    });

    function getAdminInfoByKey(key, placementElementId) {
        // Fetch admin info by key from the server
        fetch(adminInfoUrl + "?key=" + encodeURIComponent(key), {
            headers: { 'Accept': 'application/json' },
            cache: 'no-store'
        })
        .then(response => {
            if (!response.ok) {
                throw new Error("HTTP error! status: " + response.status);
            } else {
                // Place the fetched info into the specified element
                response.json().then(data => {
                    const placementElement = document.getElementById(placementElementId);
                    if (placementElement) {
                        // Make sure it's a number before displaying, otherwise show '--'
                        const value = Number(data.value);
                        if (key === 'activeProjectCount') {
                            placementElement.textContent = Number.isFinite(value) ? value.toLocaleString() + " active" : '--';
                        } else {
                            placementElement.textContent = Number.isFinite(value) ? value.toLocaleString() : '--';
                        }
                    }
                });
            }
        });
    }

    function pollOnlineUsers() {
        const countEl = document.getElementById('onlineUsersCount');
        const deltaEl = document.getElementById('onlineUsersDelta');
        const metaEl = document.getElementById('onlineUsersMeta');

        if (!countEl || !endpoint) return;

        let previousCount = Number.isFinite(Number(countEl.textContent.trim()))
            ? Number(countEl.textContent.trim())
            : null;

        async function refreshOnlineUsers() {
            // Pause background polling when tab is hidden
            if (document.hidden) return;

            try {
                const res = await fetch(endpoint, {
                    headers: { 'Accept': 'application/json' },
                    cache: 'no-store'
                });

                if (!res.ok) throw new Error("HTTP " + res.status);

                const data = await res.json();
                const current = Number(data.totalOnlineUsers);
                if (!Number.isFinite(current)) return;

                countEl.textContent = current.toLocaleString();

                if (previousCount !== null && current !== previousCount) {
                    const diff = current - previousCount;
                    const sign = diff > 0 ? '+' : '';
                    deltaEl.textContent = "" + sign + diff.toLocaleString();
                    deltaEl.className = 'badge rounded-pill small';
                    if (diff > 0) {
                        deltaEl.className += ' text-bg-success text-success border border-success-subtle';
                    } else {
                        deltaEl.className += ' text-bg-secondary border';
                    }
                } else {
                    deltaEl.textContent = 'Live';
                    deltaEl.className = 'badge rounded-pill text-bg-light border text-body-secondary small';
                }

                if (data.windowLabel) {
                    metaEl.textContent = data.windowLabel + " · Click for system activity";
                }

                previousCount = current;
            } catch (err) {
                deltaEl.textContent = 'Stale';
                deltaEl.className = 'badge rounded-pill text-bg-warning-subtle text-warning-emphasis border border-warning-subtle small';
            }
        }

        // Poll every 15–30s;
        setInterval(refreshOnlineUsers, 15000);
        document.addEventListener('visibilitychange', () => {
            if (!document.hidden) refreshOnlineUsers();
        });
    }

</asset:script>

</body>
</html>