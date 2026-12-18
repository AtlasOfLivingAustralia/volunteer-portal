<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <cl:addApplicationMetaTags/>
    <asset:link rel="shortcut icon" href="favicon.ico" type="image/x-icon"/>

    <title><g:layoutTitle default="DigiVol Admin"/></title>

    <asset:stylesheet href="digivol.css"/>
    <g:render template="/layouts/jsUrls" />
    <g:layoutHead />

    <g:render template="/layouts/commonCss" />

    %{--<!-- HTML5 shim and Respond.js for IE8 support of HTML5 elements and media queries -->--}%
    <!--[if lt IE 9]>
      <script src="https://oss.maxcdn.com/html5shiv/3.7.2/html5shiv.min.js"></script>
      <script src="https://oss.maxcdn.com/respond/1.4.2/respond.min.js"></script>
    <![endif]-->
</head>

<body class="d-flex flex-column min-vh-100 bg-light">

    <!-- ========== TOP BAR ========== -->
    <header class="dv-topbar bg-white d-flex flex-wrap align-items-stretch">

        <!-- GSP: swap the text for your logo image, logoDigivol.png -->
%{--        <a class="dv-brand" href="/digivol/">DigiVol</a>--}%
        <g:link uri="${grailsApplication.config.getProperty("grails.serverURL", String) ?: '/'}" class="dv-brand digivol-logo me-2">
            <asset:image src="digivol-admin.svg" style="width: 145px; height: 27px;" class="d-block align-text-top bg-transparent"/>
        </g:link>

        <div class="d-flex d-xl-none align-items-center ms-auto px-3 gap-2">
            <button type="button" class="btn btn-outline-secondary btn-sm d-lg-none"
                data-bs-toggle="offcanvas" data-bs-target="#adminSidebar" aria-controls="adminSidebar">
                <i class="bi bi-layout-sidebar-inset me-1" aria-hidden="true"></i>Admin Menu
            </button>
            <button type="button" class="btn btn-outline-secondary btn-sm"
                data-bs-toggle="collapse" data-bs-target="#siteNav" aria-controls="siteNav"
                aria-expanded="false" aria-label="Toggle site navigation">
                <i class="bi bi-list" aria-hidden="true"></i>
            </button>
        </div>

        <div id="siteNav" class="collapse d-xl-flex flex-grow-1 align-items-center justify-content-between px-3 py-2">
            <g:form controller="project" action="list" class="my-1" role="search" method="GET">
                <div class="input-group input-group-sm">
                    <input type="search" name="q" class="form-control" placeholder="Search e.g. Bivalve" aria-label="Search expeditions">
                    <button type="submit" class="btn btn-outline-secondary" aria-label="Search">
                        <i class="bi bi-search" aria-hidden="true"></i>
                    </button>
                </div>
            </g:form>

            <nav aria-label="Site">
                <ul class="nav flex-column flex-xl-row small">
                    <li class="nav-item"><g:link uri="${grailsApplication.config.getProperty("grails.serverURL", String) ?: '/'}" class="nav-link">Home</g:link></li>
                    <li class="nav-item"><g:link controller="institution" action="list" class="nav-link">Institutions</g:link></li>
                    <li class="nav-item"><g:link controller="project" action="list" class="nav-link">Expeditions</g:link></li>
                    <!-- GSP: keep your existing code that builds this menu from the landing pages -->
%{--                    <li class="nav-item dropdown">--}%
%{--                        <a class="nav-link dropdown-toggle" href="#" id="cameraTrapsMenu" role="button" data-bs-toggle="dropdown" aria-expanded="false">--}%
%{--                            <i class="bi bi-camera-fill me-1" aria-hidden="true"></i>Camera Traps--}%
%{--                        </a>--}%
%{--                        <ul class="dropdown-menu" aria-labelledby="cameraTrapsMenu">--}%
%{--                            <li><a class="dropdown-item" href="/digivol/wildlife-spotter">Wildlife Spotter</a></li>--}%
%{--                            <li><a class="dropdown-item" href="/digivol/Bushfire-Recovery-Projects">Bushfire Recovery Projects</a></li>--}%
%{--                        </ul>--}%
%{--                    </li>--}%
                    <cl:showLandingPage />
                    <li class="nav-item"><g:link controller="tutorials" action="index" class="nav-link">Tutorials</g:link></li>
                    <li class="nav-item"><g:link controller="forum" action="index" class="nav-link">Forum</g:link></li>

                    <!-- Logged In Starts -->
                    <cl:isNotLoggedIn>
                        <li class="nav-item">
                            <cl:loginLink class="nav-link"><i class="bi bi-person-fill menu-icon" aria-hidden="true"></i> Log in</cl:loginLink>
                        </li>
                    </cl:isNotLoggedIn>
                    <cl:isLoggedIn>
                        <li class="nav-item dropdown ${pageProperty(name: 'page.selectedNavItem') == 'userDashboard' ? 'active' : ''}">
                            <a href="#" class="nav-link dropdown-toggle" data-bs-toggle="dropdown" id="profileDropdownMenuLink">
                                <span class="bi bi-person-fill menu-icon" aria-hidden="true"></span>
                                <!-- My Profile -->
                                <g:message code="action.myProfile" />
                            </a>

                            <g:render template="/layouts/profileDropDown"/>
                        </li>
                        <cl:ifAdmin>
                            <li class="nav-item flex-nowrap ${pageProperty(name: 'page.selectedNavItem') == 'bvpadmin' ? 'active' : ''}">
                                <a class="nav-link active" href="${g.createLink(controller: 'admin')}"><i class="bi bi-gear-fill menu-icon me-1" aria-hidden="true"></i>Admin</a>
                            </li>
                        </cl:ifAdmin>
                    </cl:isLoggedIn>
                    <!-- Logged In Ends -->

%{--                    <li class="nav-item dropdown">--}%
%{--                        <a class="nav-link dropdown-toggle" href="#" id="profileMenu" role="button" data-bs-toggle="dropdown" aria-expanded="false">--}%
%{--                            <i class="bi bi-person-fill me-1" aria-hidden="true"></i>My Profile--}%
%{--                        </a>--}%
%{--                        <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="profileMenu">--}%
%{--                            <!-- GSP: current user's name and email -->--}%
%{--                            <li class="px-3 py-1">--}%
%{--                                <strong class="d-block">User name</strong>--}%
%{--                                <span class="small text-muted">user@example.org</span>--}%
%{--                            </li>--}%
%{--                            <li><hr class="dropdown-divider"></li>--}%
%{--                            <li><a class="dropdown-item" href="https://auth.ala.org.au/userdetails/my-profile" target="_blank" rel="noopener">View Profile</a></li>--}%
%{--                            <li><a class="dropdown-item" href="/digivol/user/notebook">Notebook</a></li>--}%
%{--                            <li><a class="dropdown-item" href="/digivol/logout">Logout</a></li>--}%
%{--                        </ul>--}%
%{--                    </li>--}%
                </ul>
            </nav>
        </div>
    </header>

    <div class="d-flex flex-grow-1">

        <!-- ========== SIDEBAR ========== -->
        <aside class="dv-sidebar offcanvas offcanvas-start bg-white border-end" tabindex="-1" id="adminSidebar" aria-labelledby="adminSidebarLabel">
            <div class="offcanvas-header border-bottom">
                <h5 class="offcanvas-title" id="adminSidebarLabel">DigiVol Admin</h5>
                <button type="button" class="btn-close" data-bs-dismiss="offcanvas" aria-label="Close"></button>
            </div>

            <div class="offcanvas-body">
                <div class="input-group input-group-sm mb-3">
                    <span class="input-group-text bg-light"><i class="bi bi-search" aria-hidden="true"></i></span>
                    <input type="search" id="sidebarToolFilter" class="form-control" placeholder="Jump to tool..." aria-label="Filter admin menu">
                </div>

                <nav id="adminSidebarNav" aria-label="Admin">
                    <ul class="nav nav-pills flex-column mb-3">
                        <li class="nav-item">
                            <a class="nav-link dv-home fw-bold" data-nav="home" href="${g.createLink(controller: 'admin')}"><i class="bi bi-grid-1x2 me-2" aria-hidden="true"></i>Admin Portal Home</a>
                        </li>
                    </ul>

                    <div class="sidebar-group mb-3">
                        <div class="dv-nav-heading">Expeditions &amp; Content</div>
                        <ul class="nav nav-pills flex-column gap-1 small">
                            <li class="nav-item"><a class="nav-link" data-nav="expeditions" href="${createLink(controller: 'project', action: 'manage')}">Expeditions</a></li>
                            <li class="nav-item"><a class="nav-link" data-nav="expedition-create" href="${createLink(controller: 'project', action: 'create')}">Create New Expedition</a></li>
                            <cl:ifSiteAdmin>
                                <li class="nav-item"><a class="nav-link" data-nav="task-uploads" href="${createLink(controller: 'task', action: 'manageProjectTaskUploads')}">Task Uploads</a></li>
                            </cl:ifSiteAdmin>
                            <li class="nav-item"><a class="nav-link" data-nav="tutorials" href="${createLink(controller: 'tutorials', action: 'manage')}">Tutorials</a></li>
                            <cl:ifSiteAdmin>
                                <li class="nav-item"><a class="nav-link" data-nav="tags" href="${createLink(controller: 'label', action: 'index')}">Tags</a></li>
                            </cl:ifSiteAdmin>
                        </ul>
                    </div>

                    <div class="sidebar-group mb-3">
                        <div class="dv-nav-heading">Schema &amp; Validation</div>
                        <ul class="nav nav-pills flex-column gap-1 small">
                            <li class="nav-item"><a class="nav-link" data-nav="templates" href="${createLink(controller: 'template', action: 'list')}">Templates</a></li>
                            <li class="nav-item"><a class="nav-link" data-nav="picklists" href="${createLink(controller: 'picklist', action: 'manage')}">Picklists</a></li>
                            <!-- Restricted -->
                            <cl:ifSiteAdmin>
                                <li class="nav-item"><a class="nav-link" data-nav="validation-rules" href="${createLink(controller: 'validationRule', action: 'list')}">Validation Rules</a></li>
                            </cl:ifSiteAdmin>
                        </ul>
                    </div>

                    <div class="sidebar-group mb-3">
                        <div class="dv-nav-heading">Institutions &amp; Users</div>
                        <ul class="nav nav-pills flex-column gap-1 small">
                            <li class="nav-item"><a class="nav-link" data-nav="institutions" href="${createLink(controller: 'institutionAdmin', action: 'index')}">Institutions</a></li>
                            <!-- Restricted: the next three -->
                            <cl:ifSiteAdmin>
                                <li class="nav-item"><a class="nav-link" data-nav="institution-admins" href="${createLink(controller: 'admin', action: 'manageInstitutionAdmins')}">Institution Admins</a></li>
                                <li class="nav-item"><a class="nav-link" data-nav="users" href="${createLink(controller: 'user', action: 'adminList')}">Users</a></li>
                                <li class="nav-item"><a class="nav-link" data-nav="user-roles" href="${createLink(controller: 'admin', action: 'manageUserRoles')}">User Roles</a></li>
                            </cl:ifSiteAdmin>
                        </ul>
                    </div>

                    <div class="sidebar-group mb-3">
                        <div class="dv-nav-heading">Community &amp; Engagement</div>
                        <ul class="nav nav-pills flex-column gap-1 small">
                            <li class="nav-item"><a class="nav-link" data-nav="messages" href="${createLink(controller: 'institutionMessage', action: 'index')}">Institution Messages</a></li>
                            <!-- Restricted: the next three -->
                            <cl:ifSiteAdmin>
                                <li class="nav-item"><a class="nav-link" data-nav="opt-outs" href="${createLink(controller: 'user', action: 'listOptOut')}">Users Opted-Out</a></li>
                                <li class="nav-item"><a class="nav-link" data-nav="badges" href="${createLink(controller: 'achievementDescription', action: 'index')}">Achievement Badges</a></li>
                                <li class="nav-item"><a class="nav-link" data-nav="honour-board" href="${createLink(controller: 'leaderBoardAdmin', action: 'index')}">Honour Board</a></li>
                            </cl:ifSiteAdmin>
                        </ul>
                    </div>

                    <!-- Restricted: the whole group -->
                    <cl:ifSiteAdmin>
                        <div class="sidebar-group mb-3">
                            <div class="dv-nav-heading">Site Appearance</div>
                            <ul class="nav nav-pills flex-column gap-1 small">
                                <li class="nav-item"><a class="nav-link" data-nav="front-page" href="${createLink(controller: 'frontPage', action: 'edit')}">Front Page Config</a></li>
                                <li class="nav-item"><a class="nav-link" data-nav="news" href="${createLink(controller: 'newsItem', action: 'manage')}">News Items</a></li>
                                <li class="nav-item"><a class="nav-link" data-nav="landing-pages" href="${createLink(controller: 'landingPageAdmin', action: 'index')}">Custom Landing Pages</a></li>
                            </ul>
                        </div>
                    </cl:ifSiteAdmin>

                    <div class="sidebar-group mb-3">
                        <div class="dv-nav-heading">Analytics &amp; System</div>
                        <ul class="nav nav-pills flex-column gap-1 small">
                            <li class="nav-item"><a class="nav-link" data-nav="reports" href="${createLink(controller: 'report', action: 'index')}">DigiVol Reporting</a></li>
                            <li class="nav-item"><a class="nav-link" data-nav="stats" href="${createLink(controller: 'stats', action: 'index')}">Stats</a></li>
                            <!-- Restricted: the next two -->
                            <cl:ifSiteAdmin>
                                <li class="nav-item"><a class="nav-link" data-nav="tools" href="${createLink(controller: 'admin', action: 'tools')}">System Tools</a></li>
                                <li class="nav-item"><a class="nav-link text-danger" data-nav="settings" href="${createLink(controller: 'setting', action: 'index')}">Advanced Settings</a></li>
                            </cl:ifSiteAdmin>
                        </ul>
                    </div>

                    <p id="sidebarNoMatch" class="small text-muted px-2 d-none">No tools match.</p>
                </nav>
            </div>
        </aside>

        <!-- ========== PAGE CONTENT ========== -->
        <main class="dv-main flex-grow-1 p-3 p-lg-4">

            <cl:messages/>
            <g:pageProperty name="page.admin-header"/>

            <g:layoutBody/>

%{--            --}%
%{--            <div class="card shadow-sm">--}%
%{--                <div class="card-header"><h2 class="fs-6 fw-bold mb-0">Card title</h2></div>--}%
%{--                <div class="card-body">Page content goes here.--}%
%{--                --}%
%{--                </div>--}%
%{--            </div>--}%


        </main>
    </div>

    <!-- ========== FOOTER ========== -->
    <footer class="bg-white border-top py-2 px-4 d-flex flex-wrap justify-content-between align-items-center gap-2 small text-muted">
        <!-- GSP: fill these from the same build values as the current admin index footer -->
        <div class="d-flex flex-wrap align-items-center gap-2">
            <span class="fw-bold text-dark">Version <g:meta name="info.app.version" /></span>
            <span>built <cl:buildDate/></span>
            <g:if env="development">
                <span class="badge bg-warning text-uppercase text-dark">Development</span>
            </g:if>
            <g:if env="test">
                <span class="badge bg-warning text-uppercase text-dark">Test</span>
            </g:if>
            <g:if env="production">
                <span class="badge bg-success text-uppercase">Production</span>
            </g:if>
%{--            <span class="badge bg-success">${grails.util.Environment.current}</span>--}%
%{--            <a class="font-monospace text-muted text-decoration-none" title="Git commit SHA"--}%
%{--               href="https://github.com/AtlasOfLivingAustralia/volunteer-portal/commit/90a286451db85e89233e7e1f6168014d46c04e4b">sha: 90a28645</a>--}%
            <a href="https://github.com/AtlasOfLivingAustralia/volunteer-portal/commit/${g.meta(name: 'info.git.commit')}" class="font-monospace text-muted text-decoration-none">
                <span class="font-monospace user-select-all" title="Git commit SHA">
                    sha: <span class="d-none d-sm-inline"><g:meta name="info.git.commit" /></span><span class="d-inline d-sm-none">${g.meta(name: 'info.git.commit')?.take(8)}</span>
                </span>
            </a>
        </div>
        <cl:ifSiteAdmin>
            <a class="text-muted text-decoration-none" href="${createLink(controller: 'admin', action: 'tools')}">System Tools</a>
        </cl:ifSiteAdmin>
    </footer>

    <g:render template="/layouts/notifications" />
    <g:render template="/layouts/ga" />
    <g:render template="/layouts/fathom" />

    <asset:javascript src="digivol.js" />
    <asset:javascript src="digivol-admin.js" />

    <!-- GSP: page scripts, if your layout places them here -->
    <asset:deferredScripts/>

  </body>
  </html>