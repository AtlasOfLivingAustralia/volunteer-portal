package au.org.ala.volunteer

import com.google.common.base.Stopwatch
import com.google.gson.GsonBuilder
import grails.converters.JSON
import grails.util.Environment
import grails.util.Metadata
import groovy.time.TimeCategory
import groovy.xml.MarkupBuilder
import org.springframework.beans.factory.annotation.Value
import org.springframework.web.util.HtmlUtils
import java.text.SimpleDateFormat
import java.util.concurrent.TimeUnit

class VolunteerTagLib {

    static namespace = 'cl'

    def authService
    def userService
    def settingsService
    def multimediaService
    def markdownService
    def institutionService
    def achievementService
    def taskService
    def adminService
    def templateService
    def projectService
    def tutorialService
    def newsItemService
    def imageService
    def s3Service

    static returnObjectForTags = ['emailForUserId', 'displayNameForUserId', 'achievementBadgeBase', 'newAchievements', 'achievementsEnabled', 'buildDate', 'myProfileAlert', 'readStatusIcon', 'newAlert', 'formatFileSize', 'createLoginLink']

    /**
     * @attr title The page title
     */
    def pageTitle = { attrs, body ->
        def appName = g.message(code: 'default.application.name').toString().toUpperCase()
        def pageName = attrs.title ?: 'Home'
        out << "$appName | $pageName"
    }

    /**
     * Renders a Bootstrap 5 invalid-feedback block for one field, or nothing when that field has no errors.
     *
     * Must be rendered as a sibling *following* the control carrying `is-invalid`: Bootstrap reveals the block
     * with `.is-invalid ~ .invalid-feedback` (bootstrap.css 2842), a general sibling selector. Placing it in a
     * different parent, or before the control, renders it permanently hidden.
     *
     * Messages are escaped explicitly rather than with encodeAsHTML(): `grails.views.gsp.codecs.taglib` is `none`
     * (application.yml 67), so nothing encodes taglib output for us, and a validation message can interpolate the
     * rejected value - which is user input.
     *
     * @attr bean REQUIRED The domain or command object carrying the errors. May be null on an unpopulated form.
     * @attr field REQUIRED The property name, matching the `field` passed to hasErrors().
     */
    def fieldError = { attrs ->
        String field = attrs.field?.toString()
        if (!field) return

        def errors = attrs.bean?.errors?.getFieldErrors(field)
        log.debug("fieldError: bean=${attrs.bean}, field=${field}, errors=${errors}")
        if (!errors) return

        out << '<div class="invalid-feedback">'
        out << errors.collect { HtmlUtils.htmlEscape(g.message(error: it).toString()) }.join('<br/>')
        out << '</div>'
    }

    def hasError = { attrs ->
        String field = attrs.field?.toString()
        if (!field) return

        def errors = attrs.bean?.errors?.getFieldErrors(field)
        log.debug("hasError: bean=${attrs.bean}, field=${field}, errors=${errors}")
        if (!errors) return

        out << 'is-invalid'
    }

    def globalErrors = { attrs ->
        def errors = attrs.bean?.errors?.globalErrors
        if (!errors) return

        out << g.render(template: '/common/notificationAlert', model: [
                style: 'danger',
                initiallyVisible: true,
                alertTitle: g.message(code: 'default.error.label', default: 'Error'),
                alertDescription: g.message(code: 'default.global.errors.description',
                        default: 'Please review the errors below and try again.'),
                // Escape before marking raw so the GSP expression codec does not encode the entities twice.
                alertList: errors.collect { HtmlUtils.htmlEscape(g.message(error: it).toString()).encodeAsRaw() }
        ])
    }

    def showCurrentUserName = { attrs, body ->
        out << userService.authService.displayName
    }

    def showCurrentUserEmail = { attrs, body ->
        out << userService.authService.email
    }

    def urlAppend = { attrs, body ->
        def base = attrs.remove('base')?.toString() ?: ''
        def path = attrs.remove('path')?.toString() ?: ''
        out << (base?.endsWith('/') ? base + path : base + '/' + path)
    }

    def isLoggedIn = { attrs, body ->
        if (authService.userId != null) {
            out << body()
        }
    }

    def isNotLoggedIn = { attrs, body ->
        if (authService.userId == null) {
            out << body()
        }
    }

    /**
     * Build navigation links to the custom landing page
     */
    def showLandingPage = { attrs, body ->
        def numberOfCustomLinksAtTopPage = grailsApplication.config.getProperty('numberOfCustomLinksAtTopPage', Integer)?.intValue() ?: 1

        List<LandingPage> landingPages = adminService.getCustomLandingPageSettings()
        def mb = new MarkupBuilder(out)
        def buildLandingPage = {
            landingPages.each {
                if (it) {
                    def shortUrl = it.shortUrl //it.id
                    def title = it.title
                    def cssClass = "nav-item"
                    String pagePropertySelectedNavItem = g.pageProperty(name: "page.selectedNavItem")?.toString()
                    cssClass += (it.shortUrl == pagePropertySelectedNavItem) ? " active" : ""

                    mb.li(class: cssClass) {
                        a(href: createLink(mapping: 'landingPage', params: [shortUrl: shortUrl]), class: "nav-link") {
                            mkp.yield(title)
                        }
                    }

                }
            }
        }
        if (landingPages.size() > numberOfCustomLinksAtTopPage) {
            mb.li(class: "nav-item dropdown") {
                a([href: "#", class: "nav-link dropdown-toggle", 'data-bs-toggle': "dropdown", "id": "landingPageDropdownMenuLink"]) {
                    span(class: 'bi bi-camera-fill', 'aria-hidden': 'true') {
                        mkp.yield("")
                    }
                    mkp.yield(' Camera Traps')
                }
                mb.ul(class: 'dropdown-menu profile-links nav-cameratrap-menu', "aria-labelledby": "landingPageDropdownMenuLink") {
                    buildLandingPage()
                }
            }
        } else {
            buildLandingPage()
        }

    }

    /**
     * @param project
     *
     */
    def ifValidator = { attrs, body ->
        Project p = attrs.project as Project
        if (userService.isValidator(p)) {
            out << body()
        }
    }

    def ifNotValidator = { attrs, body ->
        Project p = attrs.project as Project
        if (!userService.isValidator(p)) {
            out << body()
        }
    }

    /**
     * Prints the contents if the user is a Site Admin OR an Institution Admin
     */
    def ifAdmin = { attrs, body ->
        if (isAdmin()) {
            out << body()
        }
    }

    /**
     * Prints the contents if the user is a Site Admin
     */
    def ifSiteAdmin = { attrs, body ->
        if (isSiteAdmin()) {
            out << body()
        }
    }

    def ifNotSiteAdmin = { attrs, body ->
        if (!isSiteAdmin()) {
            out << body()
        }
    }

    /**
     * @attr institution The institution to test against
     */
    def ifInstitutionAdmin = { attrs, body ->
        if (isSiteAdmin()) {
            out << body()
        } else if (attrs.institution && isInstitutionAdmin(attrs.institution as Institution)) {
            out << body()
        } else if (attrs.project) {
            Project p = attrs.project as Project
            if (isInstitutionAdmin(p.institution)) {
                out << body()
            }
        }
    }

    /**
     * Displays a button for use with templates. It checks if the user has access to edit the template passed in
     * the parameters and displays an active or disabled button depending on the permission returned.
     * Required attributes:
     * @attr template the template instance
     * @attr styleClass the CSS class to add to the button
     * @attr id the HTML ID of the element
     * @attr label the button label
     */
    def templateEditableButton = { attrs, body ->
        def editAllowed = false
        if (isSiteAdmin()) {
            editAllowed = true
        } else if (attrs.template) {
            def templatePermissions = templateService.getTemplatePermissions(attrs.template)
            if (templatePermissions.canEdit) {
                editAllowed = true
            }
        }

        if (editAllowed) {
            out << "<button class=\"${attrs.styleClass}\" id=\"${attrs.id}\">${attrs.label}</button>"
        } else {
            out << "<button class=\"${attrs.styleClass}\" style=\\\"pointer-events: auto;\\\" id=\"${attrs.id}\" " +
                    "title=\"${message(code: 'template.edit.button.nopermission', default: 'Not allowed')}\" disabled>${attrs.label}</button>"
        }
    }

    /**
     * @attr project The Project.
     */
    def hasProjectBackgroundImage = { attrs, body ->
        String bgImagePath = projectService.getBackgroundImage(attrs.project as Project)
        if (bgImagePath) {
            out << body()
        }
    }

    def hasNoProjectBackgroundImage = { attrs, body ->
        String bgImagePath = projectService.getBackgroundImage(attrs.project as Project)
        if (!bgImagePath) {
            out << body()
        }
    }

    def backgroundImageUrl = { attrs, body ->
        out << projectService.getBackgroundImage(attrs.project as Project) + "?" +
                projectService.cacheBust(attrs.project as Project)
    }

    /**
     * Creates an image element from the background image of a project
     * @attr project The project
     * @attr class Any CSS class to add to the element
     * @attr style Any custom CSS style to add to the element
     */
    def backgroundImage = { attrs, body ->
        def backgroundImageUrl = projectService.getBackgroundImage(attrs.project as Project) + "?" +
                projectService.cacheBust(attrs.project as Project)
        def cssClass = attrs.remove("class")
        def style = attrs.remove("style")

        out << "<img src="
        out << backgroundImageUrl
        if (cssClass) out << " class=\"${cssClass.encodeAsHTML()}\""
        if (style) out << " style=\"${style.encodeAsHTML()}\""
        out << " />"
    }

    /**
     * Creates an image element from the featured image of a project.
     * @attr project The Project
     * @attr class Any CSS class to add to the element
     * @attr style Any custom style added to the element
     * @attr dataErrorUrl A URL to an image if no featured image can be found.
     * @attr width The image width
     * @attr height The image height
     * @attr alt The alt text for the image
     * @attr title The title for the image
     * @attr preLoad if true, allows for pre-load and resizing (jquery plugin)
     */
    def featuredImage = { attrs, body ->
        def featuredImageUrl = projectService.getFeaturedImage(attrs.project as Project) + "?" +
                projectService.cacheBust(attrs.project as Project)
        def cssClass = attrs.remove("class")
        def style = attrs.remove("style")
        def dataErrorUrl = attrs.remove("data-error-url")
        def width = attrs.remove("width")
        def height = attrs.remove("height")
        def alt = attrs.remove("alt")
        def title = attrs.remove("title")

        out << "<img "
        out << "src="
        out << featuredImageUrl
        if (cssClass) out << " class=\"${cssClass.encodeAsHTML()}\""
        if (style) out << " style=\"${style.encodeAsHTML()}\""
        if (dataErrorUrl) out << " data-error-url=\"${dataErrorUrl.encodeAsHTML()}\""
        if (width) out << " width=\"${width.encodeAsHTML()}\""
        if (height) out << " height=\"${height.encodeAsHTML()}\""
        if (alt) out << " alt=\"${alt.encodeAsHTML()}\""
        if (title) out << " title=\"${title.encodeAsHTML()}\""
        out << " />"
    }

    /**
     * Gets the metadata for the projects featured image.
     * @param project the project to search
     * @return a map of metadata for the image file or null if none exists. Returns null if project is not provided.
     */
    def featuredImageMetaData = { attrs, body ->
        def project = attrs.project as Project
        def imageMetadata = projectService.getFeaturedImageMetadata(project)

        def mb = new MarkupBuilder(out)
        mb.div(class: "list-group list-group-flush") {
            imageMetadata.each { key, value ->
                div(class: "list-group-item d-flex justify-content-between align-items-start py-2 fs-7") {
                    span(class: "fw-medium text-dark") {
                        mkp.yield(key)
                    }
                    span(class: "text-muted font-monospace") {
                        if (key.equalsIgnoreCase("lastModified")) {
                            def date = new Date(value as Long)
                            def formattedDate = date.format("yyyy-MM-dd HH:mm:ss") as String
                            mkp.yield(formattedDate)
                        } else if (key.equalsIgnoreCase("size")) {
                            mkp.yieldUnescaped(PrettySize.toPrettySize(BigInteger.valueOf(value as Long)) as String)
                        } else {
                            mkp.yield(value)
                        }
                    }
                }
            }
        }
    }

    def featuredImageFilename = { attrs, body ->
        def project = attrs.project as Project
        def imageMetadata = projectService.getFeaturedImageMetadata(project)
        out << imageMetadata?.filename
    }

    /**
     * Renders the body content if the project has a featured image.
     * @attr project The Project.
     */
    def ifProjectHasFeaturedImage = { attrs, body ->
        if (projectService.hasFeaturedImage(attrs.project as Project)) {
            out << body()
        }
    }

    def ifProjectHasNoFeaturedImage = { attrs, body ->
        if (!projectService.hasFeaturedImage(attrs.project as Project)) {
            out << body()
        }
    }

    private boolean isInstitutionAdmin(Institution institution) {
        //return isAdmin() || userService.isInstitutionAdmin(institution)
        return userService.isInstitutionAdmin(institution)
    }

    private boolean isSiteAdmin() {
        return userService.isSiteAdmin()
    }

    private boolean isAdmin() {
        return userService.isSiteAdmin() || userService.isInstitutionAdmin()
    }

    /**
     * @attr placement (one of 'top', 'bottom', 'left', 'right', 'auto' (default))
     * @attr customClass optional custom class to add to the help button
     * @attr html allows HTML to be displayed in the help text, defaults to true
     * @attr sanitize allows HTML to be sanitized, defaults to true. If html is true, sanitize will be ignored (set to true)
     */
    def helpText = { attrs, body ->
        def mb = new MarkupBuilder(out)
        def helpText = (body() as String)?.trim()?.replaceAll("[\r\n]", "")
        if (helpText) {
            helpText = markdownService.renderMarkdown(helpText)

            def attributes = [type: 'button', class: 'fieldHelp', title: helpText, 'aria-label': 'Field help']
            if (attrs.placement) {
                attributes.placement = attrs.placement
            }

            if (attrs.customClass) {
                attributes.class << " " + attrs.customClass
            }

            if (attrs.customStyle) {
                attributes.style = attrs.customStyle
            }

            if (attrs.html) {
                attributes.html = attrs.html
            }
            if (attrs.sanitize) {
                if (attrs.html == true) {
                    log.warn("helpText tag: html is true, so sanitize will be ignored")
                    attributes.sanitize = true
                } else {
                    attributes.sanitize = attrs.sanitize
                }
            }

            mb.button(attributes) {
                span(class: 'help-container') {
                    mb.img(src: resource(dir: 'images', file: 'info-square-open.svg'), class: 'field-help-icon', alt: '', 'aria-hidden': 'true')
                }
            }
        } else {
            mb.mkp.yieldUnescaped("&nbsp;")
        }
    }

    /**
     * Writes a para with date last updated.
     *
     * @param date
     */
    def lastUpdated = { attrs ->
        if (attrs.date) {
            out << "<p class='lastUpdated'>last updated: ${attrs.date}</p>"
        }
    }

    def messages = { attrs, body ->

        if (flash.message) {
            out << '<div class="alert alert-info" style="margin-top:10px">' + flash.message + '</div>'
        }

        if (flash.systemMessage) {
            out << '<div class="alert alert-error bvp-system-message" style="margin-top:10px">' + flash.systemMessage + '</div>'
        }
    }

    /**
     * @param task The task instance
     */
    def validationStatus = { attrs, body ->

        def taskInstance = attrs.task as Task

        if (taskInstance) {
            def validator = null
            List transcribers = []
            if (taskInstance.fullyValidatedBy) {
                validator = userService.detailsForUserId(taskInstance?.fullyValidatedBy)
            }

            if (taskInstance.isFullyTranscribed) {
                taskInstance.transcriptions.each {
                    if (it.dateFullyTranscribed) {
                        transcribers << [user: userService.detailsForUserId(it.fullyTranscribedBy), dateFullyTranscribed: it.dateFullyTranscribed]
                    }
                }
            }
            transcribers.each { transcriber ->
                out << web.badge(badge: 'transcribed') {
                    HtmlUtils.htmlEscape("Transcribed by ${transcriber.user?.displayName} on ${transcriber.dateFullyTranscribed?.format("yyyy-MM-dd HH:mm:ss")}")
                }
            }

            if (validator) {
                def status = "Not yet validated"
                def badgeType = 'neutral'
                if (!taskInstance.isValid) {
                    status = "Partially validated by ${validator.displayName} on ${taskInstance?.dateFullyValidated?.format("yyyy-MM-dd HH:mm:ss")}"
                    badgeType = 'in-progress'
                } else if (taskInstance.isValid) {
                    status = "Validated by ${validator.displayName} on ${taskInstance?.dateFullyValidated?.format("yyyy-MM-dd HH:mm:ss")}"
                    badgeType = 'validated'
                }
                out << web.badge(badge: badgeType) {
                    HtmlUtils.htmlEscape(status)
                }
            }

        }
    }

    def transcribers = { attrs ->
        def taskInstance = attrs.task as Task
        def transcriptionList = attrs.transcriptionList ? attrs.transcriptionList as List<Transcription> : []
        def printEmptyRow = attrs.printEmptyRow ? Boolean.valueOf(attrs.printEmptyRow as String) : false
        if (taskInstance) {
            taskInstance.attach()
            transcriptionList = taskInstance.transcriptions?.sort { it.dateFullyTranscribed }?.reverse() ?: []
        } else {
            transcriptionList = transcriptionList?.sort { it.dateFullyTranscribed }?.reverse() ?: []
        }

        out << "<div class=\"bg-body-tertiary p-2 list-group list-group-flush rounded border small\">"

        int transcribedCount = 0
        transcriptionList.each { transcription ->
            if (transcription.dateFullyTranscribed) {
                out << "<div class=\"list-group-item d-flex justify-content-between py-2 border-light-subtle\">"
                out << "    <span class=\"fw-medium text-dark\">" +
                        "<a href=\"#\" class=\"scroll-link\" data-target-transcription=\"transcription-${transcription.fullyTranscribedBy}\">" +
                        "${cl.displayNameForUserId(id: transcription.fullyTranscribedBy) ?: '<span class=\"muted\">unknown</span>'}</a></span>"
                out << "    <span class=\"text-muted font-monospace\">${transcription.dateFullyTranscribed?.format("yyyy-MM-dd HH:mm:ss")}</span>"
                out << "</div>"
//                out << "<div class='list-group-item d-flex justify-content-between align-items-start py-2 fs-7'>"
//                out << "${transcription.dateFullyTranscribed?.format("yyyy-MM-dd HH:mm:ss")} by "
//                out << "${cl.displayNameForUserId(id: transcription.fullyTranscribedBy) ?: '<span class=\"muted\">unknown</span>'}"
//                out << "</div>"
                transcribedCount++
            }
        }
        if (transcribedCount == 0 && printEmptyRow) {
            out << "<div class='list-group-item d-flex justify-content-between align-items-start py-2 fs-7'>"
            out << "<span class=\"muted\">Not transcribed</span>"
            out << "</div>"
        }
        out << "</div>"
    }

    /**
     * @attr userId User id
     */
    def userDisplayName = { attrs, body ->
        if (attrs.userId) {
            def user = userService.detailsForUserId(attrs.userId)
            def mb = new MarkupBuilder(out)
            mb.span(class: 'userDisplayName') {
                if (user) {
                    mkp.yield(user.displayName)
                } else {
                    mkp.yield(attrs.userId)
                }
            }
        }
    }

    /**
     * @attr title //REQUIRED
     * @attr selectedNavItem* @attr crumbLabel* @attr hideTitle* @attr hideCrumbs* @attr complexBodyMarkup
     */
    def headerContent = { attrs, body ->

        def mb = new MarkupBuilder(out)
        def bodyContent = body.call()
        def crumbLabel = attrs.crumbLabel ?: attrs.title ?: ""

        if (attrs.selectedNavItem) {
            sitemesh.parameter(name: 'selectedNavItem', value: attrs.selectedNavItem)
        }

        final int maxBreadcrumbLabelLength = 42

        sitemesh.captureContent(tag: 'page-header') {

            def crumbList = []
            def keyIndex = 1

            if (pageScope.crumbs) {
                crumbList = pageScope.crumbs
            } else {
                Map crumb
                while (crumb = attrs.getAt("breadcrumb${keyIndex++}")) {
                    crumbList << crumb
                }
            }

            if (!attrs.hideCrumbs) {
                mb.nav('aria-label': 'breadcrumb') {
                    mb.ul(class: 'breadcrumb-list') {
                        li {
                            a(href: createLink(uri: '/')) {
                                mkp.yield(message(code: 'default.home.label'))
                            }
                        }
                        if (crumbList) {
                            for (int i = 0; i < crumbList?.size(); i++) {
                                def item = crumbList[i]
                                li {
                                    span(class: 'bi bi-chevron-right', 'aria-hidden': 'true') {
                                        mkp.yield(' ')
                                    }
                                    a(href: item.link) {
                                        String itemLabel = item.label?.toString() ?: ''
                                        boolean truncateItemLabel = itemLabel.length() > maxBreadcrumbLabelLength
                                        if (truncateItemLabel) {
                                            span(class: 'breadcrumb-label is-truncated', title: itemLabel) {
                                                span(class: 'visually-hidden') {
                                                    mkp.yield(itemLabel)
                                                }
                                                span(class: 'breadcrumb-label-start', 'aria-hidden': 'true') {
                                                    mkp.yield(itemLabel)
                                                }
                                                span(class: 'breadcrumb-label-ellipsis', 'aria-hidden': 'true') {
                                                    mkp.yield('...')
                                                }
                                                span(class: 'breadcrumb-label-end', 'aria-hidden': 'true') {
                                                    mkp.yield(itemLabel)
                                                }
                                            }
                                        } else {
                                            span(class: 'breadcrumb-label', title: itemLabel) {
                                                mkp.yield(itemLabel)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        li(class: 'active') {
                            span(class: 'bi bi-chevron-right', 'aria-hidden': 'true') {
                                mkp.yield(' ')
                            }
                            String activeLabel = crumbLabel?.toString() ?: ''
                            boolean truncateActiveLabel = activeLabel.length() > maxBreadcrumbLabelLength
                            if (truncateActiveLabel) {
                                span(class: 'breadcrumb-label is-truncated', title: activeLabel) {
                                    span(class: 'visually-hidden') {
                                        mkp.yield(activeLabel)
                                    }
                                    span(class: 'breadcrumb-label-start', 'aria-hidden': 'true') {
                                        mkp.yield(activeLabel)
                                    }
                                    span(class: 'breadcrumb-label-ellipsis', 'aria-hidden': 'true') {
                                        mkp.yield('...')
                                    }
                                    span(class: 'breadcrumb-label-end', 'aria-hidden': 'true') {
                                        mkp.yield(activeLabel)
                                    }
                                }
                            } else {
                                span(class: 'breadcrumb-label', title: activeLabel) {
                                    mkp.yield(activeLabel)
                                }
                            }
                        }
                    }
                }
            }


        }

        sitemesh.captureContent(tag: 'page-title') {
            def heading = ""
            if (!attrs.hideTitle) {
                heading = attrs.title
            }

            if (attrs.complexBodyMarkup) {
                mb.mkp.yieldUnescaped(bodyContent)
            } else {
                mb.div(class: "row") {
                    div(class: "col-sm-12") {
                        if (heading) {
                            mb.h1(class: 'bvp-heading') {
                                mkp.yield(attrs.title)
                            }
                        }
                        mb.mkp.yieldUnescaped(bodyContent)
                    }
                }
            }
        }
    }

    /**
     * Captures the header for the admin layout. The body may contain header actions and set
     * pageScope.crumbs. Additional crumbs (or breadcrumb1, breadcrumb2, ...) should omit
     * the automatically added Admin link.
     *
     * @attr title The page title
     * @attr description The page description (optional)
     * @attr crumbLabel The current breadcrumb label (defaults to title)
     * @attr hideTitle Hide the page title
     * @attr hideCrumbs Hide the breadcrumbs
     */
    def adminHeaderContent = { attrs, body ->
        def bodyContent = body.call()
        def crumbList = pageScope.crumbs ?: []
        if (!crumbList) {
            int keyIndex = 1
            Map crumb
            while (crumb = attrs.getAt("breadcrumb${keyIndex++}")) {
                crumbList << crumb
            }
        }
        def crumbLabel = attrs.crumbLabel ?: attrs.title

        sitemesh.captureContent(tag: 'admin-header') {
            def mb = new MarkupBuilder(out)
            if (!attrs.hideCrumbs) {
                mb.nav('aria-label': 'breadcrumb') {
                    ol(class: 'breadcrumb small mb-3') {
                        li(class: 'breadcrumb-item') {
                            a(href: createLink(controller: 'admin', action: 'index')) {
                                mkp.yield('Admin')
                            }
                        }
                        crumbList.each { crumb ->
                            li(class: 'breadcrumb-item') {
                                a(href: crumb.link) {
                                    mkp.yield(crumb.label)
                                }
                            }
                        }
                        if (crumbLabel) {
                            li(class: 'breadcrumb-item active', 'aria-current': 'page') {
                                mkp.yield(crumbLabel)
                            }
                        }
                    }
                }
            }
            if (!attrs.hideTitle && attrs.title) {
                mb.h1(class: 'h3 mb-4') {
                    mkp.yield(attrs.title)
                }
                if (attrs.description) {
                    mb.p(class: 'text-body-secondary mb-0') {
                        mkp.yield(attrs.description)
                    }
                }
            }
            mb.mkp.yieldUnescaped(bodyContent)
        }
    }

    def readStatusIcon = { attrs, body ->
        def unReadList = taskService.getUnreadValidatedTasks(attrs.project, userService.currentUser?.userId)
        if (attrs.taskId in (unReadList)) {
            out << '<span class="bi bi-envelope-fill" style="color:#000192" role="img" aria-label="Unread validated task"></span>'
        } else {
            out << '<span class="bi bi-check-lg" role="img" aria-label="No unread validation"></span>'
        }
    }

    def spinner = { attrs, body ->
        out << '<i class="bi bi-gear-fill icon-spin icon-2x" aria-hidden="true"></i>'
    }

    def sequenceThumbnail = { attrs, body ->
        def project = attrs.project
        def seq = attrs.seqNo as String
        def task = taskService.findByProjectAndFieldValue(project, "sequenceNumber", seq)
        if (task) {
            attrs.task = task
            out << multimediaThumbnail(attrs, body)
        }
    }

    def multimediaForSize = { attrs, body ->
        def mm = attrs.multimedia as Multimedia
        if (!mm) {
            log.warn("No multimedia provided for multimediaForSize tag")
            return
        }
        def size = attrs.size as String
        def width = attrs.width
        def style = attrs.style
        if (!TaskService.THUMB_SIZES.containsKey(size)) {
            log.warn("Unknown thumbnail size requested: ${size}")
            return
        }

        def url
        if (s3Service.isS3Enabled() && mm.filePath?.startsWith(S3Service.S3_PREFIX)) {
            url = g.createLink(
                    mapping: 'taskImage',
                    params: [
                            multimediaId      : mm.id.toString(),
                            externalIdentifier: mm.task.externalIdentifier,
                            size              : size
                    ]
            )
        } else {
            url = multimediaService.getImageUrl(mm, size)
        }

        out << "<img src=\"${url}\""
        if (width) out << " width=\"${width}\""
        if (style) out << " style=\"${style}\""
        out << " />"
    }

    def multimediaThumbnail = { attrs, body ->
        Stopwatch sw = Stopwatch.createStarted()
        def url = ''
        def fullUrl = ''
        def mm = attrs.multimedia as Multimedia
        if (mm) {
            if (s3Service.isS3Enabled() && mm.filePath?.startsWith(S3Service.S3_PREFIX)) {
                url = g.createLink(
                        mapping: 'taskImage',
                        params: [
                                multimediaId      : mm.id.toString(),
                                externalIdentifier: mm.task.externalIdentifier,
                                size              : 'thumb'
                        ]
                )
                fullUrl = g.createLink(
                        mapping: 'taskImage',
                        params: [
                                multimediaId      : mm.id.toString(),
                                externalIdentifier: mm.task.externalIdentifier
                        ]
                )
            } else {
                url = multimediaService.getImageThumbnailUrl(mm)
                fullUrl = multimediaService.getImageUrl(mm)
            }
        }

        if (!url) {
            // sample
            url = resource(file: '/sample-task-thumbnail.jpg')
        }
        if (!fullUrl) {
            fullUrl = resource(file: '/sample-task.jpg')
        }

        if (url) {
            out << "<img src=\"${url}\" data-full-src=\"$fullUrl\"/>"
            out << "<img class=\"d-none\" src=\"$fullUrl\"/>"
        }
        log.debug("multimediaThumbnail: ${sw.stop().elapsed(TimeUnit.SECONDS)}")
    }

    def taskThumbnail = { attrs, body ->
        Stopwatch sw = Stopwatch.createStarted()
        def task
        if (attrs.taskId) task = Task.get(attrs.taskId as long) as Task
        else if (attrs.task) task = attrs.task as Task

        def fixedHeight = attrs.fixedHeight ? Boolean.valueOf(attrs.fixedHeight as String) : true
        def height = attrs.height as Integer
        def withHidden = attrs.withHidden
        def openFullImage = attrs.openFullImage
        def noStyles = attrs.noStyles ? Boolean.valueOf(attrs.noStyles as String) : false
        def customCss = attrs.customCss

        log.debug("taskThumbnail: fixedHeight=${fixedHeight}, height=${height}, withHidden=${withHidden}, openFullImage=${openFullImage}, noStyles=${noStyles}, customCss=${customCss}")

        if (withHidden == null) withHidden = false
        if (openFullImage == null) openFullImage = false
        if (height == null) {
            height = 100
            fixedHeight = true // override fixedHeight to true if height is not provided
        }
        if (customCss) {
            noStyles = false
        }

        if (task) {
            def url = "", fullUrl = ''
            final Multimedia mm = task.multimedia?.first()
            if (mm != null) {
                if (s3Service.isS3Enabled() && mm.filePath?.startsWith(S3Service.S3_PREFIX)) {
                    url = g.createLink(
                            mapping: 'taskImage',
                            params: [
                                    multimediaId      : mm.id.toString(),
                                    externalIdentifier: URLEncoder.encode(mm.task.externalIdentifier, "UTF-8"),
                                    size              : 'thumb'
                            ]
                    )
                    fullUrl = g.createLink(
                            mapping: 'taskImage',
                            params: [
                                    multimediaId      : mm.id.toString(),
                                    externalIdentifier: URLEncoder.encode(mm.task.externalIdentifier, "UTF-8")
                            ],
                            // Add server URL to the full image link to ensure it works in emails and other contexts where relative links may not resolve correctly
                            absolute: true
                    )
                } else {
                    url = multimediaService.getImageThumbnailUrl(mm)
                    fullUrl = multimediaService.getImageUrl(mm)
                }
            }

            def imageExists = true
            try {
                // URL encode the fullUrl to handle spaces and special characters
                //def connection = new URL(URLEncoder.encode(fullUrl, "UTF-8")).openConnection()
                def connection = new URL(fullUrl).openConnection()
                connection.setRequestMethod("HEAD")
                connection.connect()
                if (connection.responseCode != 200) {
                    imageExists = false
                }
            } catch (Exception e) {
                log.error("Error checking task image URL: ${e.message}")
                imageExists = false
            }

            if (task.project.projectType.name == ProjectType.PROJECT_TYPE_AUDIO) {
                url = resource(file: '/icons-audio-52.png')
            }

            if (!url || !imageExists) {
                // sample
                url = resource(file: '/sample-task-thumbnail.jpg')
            }
            if (!fullUrl || !imageExists) {
                fullUrl = resource(file: '/sample-task.jpg')
            }

            if (url && task.project.projectType.name != ProjectType.PROJECT_TYPE_AUDIO) {
                String image = "<img src=\"${url}\" data-full-src=\"$fullUrl\" "
                if (fixedHeight && !noStyles) {
                    image += "style=\"max-height:${height}px\" "
                }
                if (!noStyles) {
                    image += "class=\"img-thumbnail ${openFullImage ? 'open-full-image' : ''} ${customCss}\" "
                }
                image += "data-task-id=${task.id} data-task-name=\"${task.externalIdentifier}\"/>"
                out << image

                if (withHidden) out << "<img class=\"hidden\" src=\"$fullUrl\"/>"
            } else {
                out << "<img src=\"${url}\" data-full-src=\"$fullUrl\" />"
                if (withHidden) out << "<img class=\"hidden\" src=\"$fullUrl\"/>"
            }

        }
        log.debug("taskThumbnail: ${sw.stop().elapsed(TimeUnit.SECONDS)}s")
    }

    /**
     * @attr startTime* @attr endTime
     */
    def timeAgo = { attrs, body ->
        def s = attrs.startTime as Date
        def e = attrs.endTime as Date
        use(TimeCategory) {
            out << "${(e - s)} ago"
        }
    }

    def navSeperator = { attrs, body ->
        out << "&nbsp;&#187;&nbsp;"
    }

    /**
     * @attr active* @attr title* @attr href
     */
    def settingsMenuItem = { attrs, body ->
        def active = attrs.active
        if (!active) {
            active = attrs.title
        }
        def target = attrs.target
        def current = pageProperty(name: 'page.pageTitle')?.toString()

        def mb = new MarkupBuilder(out)
        mb.li(class: "list-group-item ${active == current ? 'active' : ''}") {
            a(href: attrs.href, target: "${target ?: ''}") {
                i(class: 'bi bi-chevron-right', 'aria-hidden': 'true') { mkp.yieldUnescaped('&nbsp;') }
                mkp.yield(attrs.title)
            }
        }
    }

    /**
     * @attr value the object to convert to JSON
     */
    def json = { attrs, body ->
        final val = (attrs.value as JSON) ?: "null"
        out << val
    }

    /**
     * @id The id of the institution
     */
    def institutionImageUrl = { attrs, body ->
        out << institutionService.getImageUrl(Institution.get(attrs.id as Long))
    }

    def imageUrlPrefix = { attrs, body ->
        def name = attrs.remove('name')
        def type = attrs.remove('type')
        if (name) {
            out << "${grailsApplication.config.getProperty('server.url', String)}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/${type}/$name"
        } else {
            out << "${grailsApplication.config.getProperty('server.url', String)}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/${type}"
        }
    }

    def sizedImage = { attrs, body ->
        def title = attrs.remove('title')
        def alt = attrs.remove('alt')
        def cssClass = attrs.remove('class')
        out << "<img src="
        out << sizedImageUrl(attrs, body)
        if (cssClass) {
            out << " class=\"${cssClass.encodeAsHTML()}\""
        }
        if (title) {
            out << " title=\"${title.encodeAsHTML()}\""
        }
        if (alt) {
            out << " alt=\"${alt.encodeAsHTML()}\""
        }
        out << "/>"
    }

    def wsPlaceholderImage = { attrs, body ->
        log.debug("No image, using placeholder image")
        def title = attrs.remove('title')
        def alt = attrs.remove('alt')
        def cssClass = attrs.remove('class')
        String imageUrl = resource(file: '/ws-placeholder-150.png')
        out << "<img src=${imageUrl}"

        if (cssClass) {
            out << " class=\"${cssClass.encodeAsHTML()}\""
        }
        if (title) {
            out << " title=\"${title.encodeAsHTML()}\""
        }
        if (alt) {
            out << " alt=\"${alt.encodeAsHTML()}\""
        }
        out << "/>"
    }

    def audioSample = { attrs, body ->
        def linkText = attrs.remove('linkText')
        out << "<a href="
        out << audioUrl(attrs, body)
        out << " aria-label=\"Audio sample\" class=\"sm2_link\">"
        if (linkText) {
            out << linkText
        }
        out << "</a>"
    }

    def sizedImageUrl = { attrs, body ->
        def prefix = attrs.remove('prefix') as String
        def name = attrs.remove('name') as String
        def width = attrs.remove('width')
        def height = attrs.remove('height')
        String format = attrs.remove('format') ?: 'jpg'
        def template = attrs.remove('template')?.toBoolean()
        def allowBroken = attrs.remove('allowBroken')?.toBoolean() ?: false
        log.debug("sizedImageUrl: prefix=$prefix, name=$name, width=$width, height=$height, format=$format, template=$template, allowBroken=$allowBroken")

        String url
        if (name) {
            // check if image exists here before creating link.
            // if image does not exist, use placeholder image
            // If template is true, always create the link
            // Except when allowBroken is true, then always use the placeholder image
            def imageName = name + "_${width}_${height}" as String
            boolean exists = imageService.imageExists(prefix, imageName, format)

            // Config - allowBroken = true, template = true
            // WS Widget grid = allowBroken = false, template = false
            // WS Detail = allowBroken = false, template = true
            if (template || (!allowBroken && template) || (!allowBroken && !template && exists)) {
                def params = [prefix: prefix, width: width, height: height, name: name, format: format, allowBroken: allowBroken]
                url = g.createLink(controller: 'image', action: 'size', mapping: 'imageSizeQuery', params: params)
            } else {
                log.debug("No image, using placeholder image")
                url = resource(file: '/ws-placeholder-150.png')
            }

        } else {
            log.debug("No image, using placeholder image")
            url = resource(file: '/ws-placeholder-150.png')
        }

        out << (template ? url.replace('%7B', '{').replace('%7D', '}') : url)
    }

    def audioUrl = { attrs, body ->
        def prefix = attrs.remove('prefix')
        def name = attrs.remove('name')
        def format = attrs.remove('format') ?: 'wav'
        def template = attrs.remove('template')?.toBoolean()
        String url = g.createLink(controller: 'image', action: 'audioFile', params: [prefix: prefix, name: name, format: format])
        out << (template ? url.replace('%7B', '{').replace('%7D', '}') : url)
    }

    /**
     * @id The id of the institution
     */
    def institutionBannerUrl = { attrs, body ->
        out << institutionService.getBannerImageUrl(Institution.get(attrs.id as Long))
    }

    /**
     * @id The id of the institution
     */
    def institutionLogoUrl = { attrs, body ->
        out << institutionService.getLogoImageUrl(Institution.get(attrs.id as Long))
    }

    /**
     * @attr institution
     */
    def ifInstitutionHasLogo = { attrs, body ->
        def institutionInstance = attrs.institution as Institution
        if (institutionService.hasLogoImage(institutionInstance)) {
            out << body()
        }
    }

    def newsItemThumbUrl = { attrs, body ->
        out << newsItemService.getImageUrl(attrs.newsItemId as long)
    }

    def ifNewsItemHasThumb = { attrs, body ->
        if (newsItemService.getImageUrl(attrs.newsItemId as long) != null) {
            out << body()
        }
    }

    def ifNewsItemHasNoImage = { attrs, body ->
        if (newsItemService.getImageUrl(attrs.newsItemId as long) == null) {
            out << body()
        }
    }

    /**
     *
     */
    def achievementBadgeBase = { attrs, body ->
        achievementService.badgeImageUrlPrefix
    }

    /**
     * @achievement The AchievementDescription
     * @id The id of the institution
     */
    def achievementBadgeUrl = { attrs, body ->
        def achievementDesc = attrs.achievement ?: AchievementDescription.get(attrs.id as Long)
        out << achievementService.getBadgeImageUrl(achievementDesc)
    }

    /**
     * @attr achievementDescription
     */
    def ifAchievementHasBadge = { attrs, body ->
        def achievementDescription = attrs.achievementDescription as AchievementDescription
        if (!achievementDescription) {
            def id = (attrs.achievementDescription ?: attrs.id) as Long
            achievementDescription = AchievementDescription.get(id)
        }
        if (achievementService.hasBadgeImage(achievementDescription)) {
            out << body()
        }
    }

    def ifAchievementHasNoBadge = { attrs, body ->
        def achievementDescription = attrs.achievementDescription as AchievementDescription
        if (!achievementDescription) {
            def id = (attrs.achievementDescription ?: attrs.id) as Long
            achievementDescription = AchievementDescription.get(id)
        }
        if (!achievementService.hasBadgeImage(achievementDescription)) {
            out << body()
        }
    }

    /**
     * @attr email* @atte name
     */
    def contactLink = { attrs, body ->
        def name = attrs.name ?: attrs.email
        def email = attrs.email
        def mb = new MarkupBuilder(out)
        if (name && email) {
            mb.a(href: "mailto:${email}") {
                mkp.yield(name)
            }
        } else if (name) {
            out << name
        }
    }

    /**
     * Gets the email address for a user as an object instead of writing it directly to the outputstream
     *
     * @attr id REQUIRED The userId to get the email address for
     */
    def emailForUserId = { attrs, body ->
        propForUserId(attrs, 'email')
    }

    /**
     * Gets the display name for a user as an object instead of writing it directly to the outputstream
     *
     * @attr id REQUIRED The userId to get the display name address for
     */
    def displayNameForUserId = { attrs, body ->
        propForUserId(attrs, 'displayName')
    }

    private def propForUserId(def attrs, String prop) {
        def id = attrs.remove('id')

        userService.propertyForUserId(id, prop)
    }

    /**
     * Output a users email or display name, fetched from userdetails.
     *
     * @attr id REQUIRED The user id to get the user details for
     * @attr displayName true to output the display name, defaults to false
     * @attr email true to output the email address, defaults to false
     */
    def userDetails = { attrs, body ->
        def id = attrs.remove('id') as String
        def displayName = Boolean.parseBoolean(attrs.remove('displayName') as String)
        def email = Boolean.parseBoolean(attrs.remove('email') as String)


        if (displayName && email) {
            log.error("Both display name and email specified, select only one!")
            throw new RuntimeException("Both display name and email specified, select only one!")
        }

        def user = userService.detailsForUserId(id)
        if (user) {
            out << (email ? user.email : displayName ? user.displayName : 'NEITHER_EMAIL_OR_DISPLAY_NAME_SPECIFIED').encodeAsHTML()
        } else {
            out << 'FAILED_TO_FIND_USER' // TODO Change this before commit
        }
    }

    /**
     * Output a users display name and email, fetched from userdetails unless it's unavailable.  If the user can't
     * be found a not found string is used instead.  The not found string can optionally be wrapped in a
     * &lt;span class="muted" /> if the muted attribute is set to true
     *
     * @attr id REQUIRED The user id to get the user details for
     * @attr notFound value to use if the user is not found
     * @attr muted set to true to wrap not found value in <span class='muted'>
     */
    def userDisplayString = { attrs, body ->
        def id = attrs.remove('id') as String
        def notFound = attrs.remove('notFound')
        def muted = Boolean.parseBoolean(attrs.remove('muted') as String)

        def user
        if (id) user = userService.detailsForUserId(id)
        else user = null

        if (user) {
            out << "${user.displayName.encodeAsHTML()}"
        } else if (muted) {
            out << "<span class='muted'>${notFound ?: id}</span>"
        } else {
            out << notFound ?: id
        }
    }

    def activityLog = { attrs, body ->
        def viewedTasks = attrs.viewedTasks ? attrs.viewedTasks as List<ViewedTask> : []
        def task = null
        if (viewedTasks) {
            task = Task.get(viewedTasks.first().taskId)
        }
        def transcriptions = attrs.transcriptions ? attrs.transcriptions as List<Transcription> : []
        def viewedTasksMatched = []
        if (transcriptions.size() > 0) {
            // Iterate through a descending sorted list of viewed tasks and find the matching transcription for each viewed task. If a match is found, add it to the matched list.
            new ArrayList<ViewedTask>(viewedTasks).sort { a, b -> b.lastUpdated <=> a.lastUpdated }.each { view ->
                if (transcriptions.find { it.task.id == view.task.id && it.fullyTranscribedBy == view.userId && isDateWithinTwoHours(it.dateFullyTranscribed, view.lastUpdated) }) {
                    // If the list already has a matched transcription against a user/viewed task, don't add it again. A user can view a task multiple times.
                    // We want to add it on the later view, so we only add it if it doesn't already exist in the list.

                    if (!viewedTasksMatched.find { it.userId == view.userId && it.task.id == view.task.id }) {
                        viewedTasksMatched << view
                    }
                }
            }
        } else {
            viewedTasksMatched = viewedTasks
        }

        out << "<div class=\"bg-body-tertiary p-2 list-group list-group-flush rounded border small\">"
        viewedTasks.sort { it.lastUpdated }.each { view ->
            out << "    <div class=\"list-group-item d-flex justify-content-between py-2 border-light-subtle\">"
            out << "        <span class=\"fw-medium text-dark\">${cl.userDisplayString(id: view.userId)}</span>"
            // If transcriptions exist, search the transcription list for the transcription that matches the viewed task and display a transcription badge.
            if (viewedTasksMatched.find { it.userId == view.userId && it.id == view.id }) {
                out << web.badge(badge: 'transcribed', class: 'ms-auto me-2') { 'Transcribed' }
            } else if (view.userId == task?.fullyValidatedBy && task?.isValid) {
                out << web.badge(badge: 'validated', class: 'ms-auto me-2') { 'Validated' }
            }
            out << "        <span class=\"text-muted font-monospace\">${view.lastUpdated?.format("yyyy-MM-dd HH:mm:ss")}</span>"
            out << "    </div>"
        }
        out << "</div>"
    }

    private def isDateWithinTwoHours(Date dateOrigin, Date dateToCheck) {
        if (!dateOrigin || !dateToCheck) {
            return false
        }
        def twoHoursInMillis = 2 * 60 * 60 * 1000 // 2 hours in milliseconds
        def timeDifference = Math.abs(dateOrigin.time - dateToCheck.time)
        return timeDifference <= twoHoursInMillis
    }


    /**
     * Output the meta tags (HTML head section) for the build meta data in application.properties
     * E.g.
     * <meta name="svn.revision" content="${g.meta(name:'svn.revision')}"/>
     * etc.
     *
     * Updated to use properties provided by build-info plugin
     */
    def addApplicationMetaTags = { attrs ->
        def metaList = [
                'app.version', 
                'app.grailsVersion',
                'build.ci',
                'build.date', 
                'build.jdk', 
                'build.number', 
                'git.branch', 
                'git.commit',
                'git.slug', 
                'git.tag', 
                'git.timestamp'
        ]
        def mb = new MarkupBuilder(out)

        mb.meta(name :'grails.env', content: "${Environment.current}")
        metaList.each {
            def content = g.meta(name: 'info.' + it)
            if (content) {
                mb.meta(name :it, content: content)
            } else {
                log.debug("info.$it not found in meta info")
            }
        }
        mb.meta(name :'java.version', content: "${System.getProperty('java.version')}")
    }

    /**
     * Gets the list of new achievements for the current user
     */
    def newAchievements = { attrs ->
        if (settingsService.getSetting(SettingDefinition.EnableMyNotebook) && settingsService.getSetting(SettingDefinition.EnableAchievementCalculations)) {
            achievementService.newAchievementsForUser(userService.currentUser)
        } else {
            []
        }
    }

    /**
     * Returns true if achievements are enabled, false otherwise
     */
    def achievementsEnabled = { attrs ->
        settingsService.getSetting(SettingDefinition.EnableMyNotebook) && settingsService.getSetting(SettingDefinition.EnableAchievementCalculations)
    }

    def buildDate = { attrs ->
        def bd = Metadata.current['info.build.date']
        log.debug("Build Date type is ${bd?.class?.name}")
        def df = new SimpleDateFormat('MMM d, yyyy')
        if (bd) {
            try {
                df.format(new SimpleDateFormat('EEE MMM dd HH:mm:ss zzz yyyy').parse(bd))
            } catch (Exception ignored) {
                df.format(new Date())
            }
        } else {
            df.format(new Date())
        }
    }

    /**
     * Truncate text at maxlength with ellipse symbol
     *
     * @attr maxlength REQUIRED
     * @attr ellipse
     */
    def truncate = { attrs, body ->
        final ELLIPSIS = attrs.ellipse ?: '…'
        def maxLength = attrs.maxlength
        final bodyText = body().replaceAll("<[^>]*>", '').trim() // strip out html tags and white space

        if (maxLength == null || !maxLength.isInteger() || maxLength.toInteger() <= 0) {
            throw new Exception("The attribute 'maxlength' must be an integer greater than 3. Provided value: $maxLength")
        } else {
            maxLength = maxLength.toInteger()
        }
        if (maxLength <= ELLIPSIS.size()) {
            throw new Exception("The attribute 'maxlength' must be greater than 3. Provided value: $maxLength")
        }
        if ((bodyText.length() + (ELLIPSIS.size() + 1)) > maxLength) {
            out << bodyText[0..maxLength - (ELLIPSIS.size() + 1)] + ELLIPSIS
        } else {
            out << bodyText
        }
    }

    /**
     * Taken from http://stackoverflow.com/a/7427266/249327
     *
     * Attr hex REQUIRED
     */
    def hexToRbg = { attrs, body ->
        String hex = attrs.hex
        String color = Integer.valueOf( hex.substring( 1, 3 ), 16 ) + "," +
                Integer.valueOf( hex.substring( 3, 5 ), 16 ) + "," +
                Integer.valueOf( hex.substring( 5, 7 ), 16 )
        out << color
    }

    def gson = new GsonBuilder().create()

    def analyticsTrackers = { attrs, body ->
        def trackers = grailsApplication.config.getProperty('digivol.trackers', List) ?: []
        switch (trackers) {
            case String:
                trackers = ((String )trackers).split(',')*.trim()
        }
        out << gson.toJson(trackers)
    }

    Closure formatFileSize = { attrs, body ->
        def size = attrs.remove('size') as long
        return PrettySize.toPrettySize(size)
    }

    /**
     * Display text describing who created the project and the date it was created on.
     * parameters
     * project - required - project instance
     */
    def projectCreatedBy = { attrs, body ->
        Project project = attrs.project
        User user = project.createdBy

        if (user){
            String date = g.formatDate(date :project.dateCreated, format: "dd MMMM, yyyy")
            out << "<small>Created by <a href=\"${createLink(controller: 'user', action: 'show',)}/${user?.id}\">${user?.displayName}</a> on ${date}.</small>"
        }
    }

    def insitutionLogos = { attrs, body ->
        def logos = settingsService.getSetting(SettingDefinition.FrontPageLogos)
        logos.each {
            out << "<img src=\"${grailsApplication.config.getProperty('server.url', String)}/${grailsApplication.config.getProperty('images.urlPrefix', String)}/logos/$it\">"
        }
    }

    @Value('${google.maps.key}')
    String mapsApiKey

    /**
     * Insert a script tag for the google maps api using the google.maps.key property if one
     * is set.
     * @attr callback The callback function to use
     */
    def googleMapsScript = { attrs, body ->
        if ( attrs.containsKey('if') && !attrs.remove('if') ) return
        def url = "https://maps.googleapis.com/maps/api/js"
        def opts = [loading: 'async', v: 'weekly']
        def callback = attrs.remove('callback')
        if (callback) {
            opts['callback'] = callback
        }
        if (mapsApiKey) {
            opts['key'] = mapsApiKey
        } else {
            log.warn("No google.maps.key config settings was found.")
        }

        if (opts) {
            url += "?" + opts.collect { "${URLEncoder.encode(it.key, 'UTF-8')}=${URLEncoder.encode(it.value, 'UTF-8')}" }.join("&")
        }
        asset.script(type: 'text/javascript', src: url, async: true, defer: true)
        asset.script(type: 'text/javascript')
            {'''
var gmapsReady = false;
function onGmapsReady() {
    gmapsReady = true;
    notify();
}
function notify() {
    if (typeof $ != 'undefined') {
        $(window).trigger('digivol.gmapsReady');
    } else {
        window.setTimeout(notify);
    }
}
'''
        }
    }

    def googleChartsScript = { attrs, body ->
        out << '<script type="text/javascript" src="https://www.google.com/jsapi"></script>'
    }


    def loginLink = { attrs, body ->
        def mb = new MarkupBuilder(out)
        mb.a([href: createLoginLink(attrs, body)] + attrs) {
            mkp.yieldUnescaped(body())
        }
    }

    /**
     * Creates the link for logging into ALA Auth
     */
    def createLoginLink = { attrs ->
        def link = g.createLink(controller: 'login', action: 'index')
        return link
    }

    /**
     * Renders a list of the users who have transcribed a Task.  Each user is rendered as a link that goes to
     * the user page.
     *
     * Used in the _taskListTable gsp.
     */
    def transcriberNames = { attrs ->

        def taskInstance = attrs.task as Task
        Set transcribers = new HashSet()
        if (taskInstance) {
            taskInstance.transcriptions.each {
                if (it.dateFullyTranscribed) {
                    transcribers << it.fullyTranscribedBy
                }
            }

            def mb = new MarkupBuilder(out)
            def transcribeUsers = transcribers ? User.findAllByUserIdInList(transcribers.toList()) : []
            if (transcribeUsers.size() > 1) {
                mb.div(class: 'dropdown') {
                    mkp.yieldUnescaped(web.badge(element: 'button', class: "bg-light text-dark border dropdown-toggle text-decoration-none",
                            "type": "button",
                            "data-bs-toggle": "dropdown",
                            "aria-expanded": "false") {
                        String label = "${transcribeUsers.size()} Transcribers"
                        if (taskInstance.isFullyTranscribed) label += " | ${taskInstance.numberOfMatchingTranscriptions} matches"
                        label
                    })

                    ul(class: "dropdown-menu dropdown-menu-end shadow-sm p-2", style: "min-width: 220px;") {
                        li {
                            mb.h6(class: "dropdown-header text-uppercase fs-7 px-2 pb-1 fw-semibold") {
                                mkp.yieldUnescaped("All Transcribers")
                            }
                        }
                        transcribeUsers.eachWithIndex { user, idx ->
                            li {
                                div(class:  "dropdown-item py-1 small") {
                                    mkp.yieldUnescaped(g.link(controller: 'user', action: 'show', id: user.id) {
                                        cl.userDetails(id: user.userId, displayName: true)
                                    })
                                }
                            }
                        }
                    }
                }
            } else if (transcribeUsers.size() > 0) {
                def user = transcribeUsers.first()
                out << "<a href=\"${createLink(controller: 'user', action: 'show',)}/${user?.id}\">${user?.displayName}</a>"
            }
        }
    }

    /**
     * Renders the options for a select list of templates, organised into categories.
     * @attr templateList REQUIRED the list of maps - [template, category]
     * @attr currentTemplateId REQUIRED the current selected template
     */
    def templateSelectOptions = { attrs ->
        log.debug("Current template ID: ${attrs.currentTemplateId}")
        def category = ""
        def output = ""
        log.debug("Template count: ${attrs.templateList?.size()}")
        attrs.templateList.each { Map row ->
            Template template = row.template as Template
            if (category != row.category) {
                category = row.category
                if (output.length() > 0) output += "</optgroup>"
                output += "<optgroup label='${HtmlUtils.htmlEscape(getTemplateCategory(category))}'>"
            }

            boolean current = attrs.currentTemplateId == template.id
            if (!template.isHidden || userService.isSiteAdmin() || current) {
                def viewName = HtmlUtils.htmlEscape(template.viewName ?: '')
                def statuses = []
                if (current) statuses << 'Current'
                if (template.isGlobal) statuses << 'Global'
                if (template.isHidden) statuses << 'Hidden'
                if (template.projects?.size() == 0) statuses << 'Unassigned'
                def status = HtmlUtils.htmlEscape(statuses.join(', '))
                def label = HtmlUtils.htmlEscape(template.name)
                output += "<option value='${template.id}' data-view-name='${viewName}' data-status='${status}' data-selection-order='${current ? 0 : 1}'${current ? " selected='selected'" : ''}>${label}</option>"
            }
        }

        if (output) output += "</optgroup>"
        out << output
    }

    /**
     * Returns a Category name for the category code provided.
     *
     * @param categoryCode the code, either c1, c2, c3 or c4.
     * @return the name of the category.
     */
    private def getTemplateCategory(def categoryCode) {
        def category
        switch (categoryCode) {
            case 'c1': category = "Global Templates"
                break
            case 'c2': category = "Hidden Templates"
                break
            case 'c4': category = "Unassigned Templates (templates not assigned to an expedition)"
                break
            default: category = "Available Templates"

        }
        return category
    }

    /**
     * Builds a Project select list with projects grouped into Insitutions.
     * @attr inactiveFlag The inactive flag to use (include active or inactive projects)
     * @attr archiveFlag The archive flag to use
     * @attr selectedProject the current project to display as selected
     */
    def projectSelectGrouped = { attrs ->
        boolean inactive = false
        boolean archived = false
        def output = ""
        def currInstitution = 0
        if (attrs.inactiveFlag) inactive = attrs.inactiveFlag
        if (attrs.archiveFlag) archived = attrs.archiveFlag
        def projectList = Project.createCriteria().list {
            and {
                eq('inactive', inactive)
                eq('archived', archived)
            }
            'institution' {
                order('name', 'asc')
            }
            order('name', 'asc')
        }
        projectList.each { Project project ->
            if (currInstitution != project.institution.id) {
                currInstitution = project.institution.id
                if (output.length() > 0) output += "</optgroup>"
                output += "<optgroup label='${project.institution.name}'>"
            }
            if (project.id == attrs.selectedProject) {
                output += "<option value='${project.id}' selected>${project.name}</option>"
            } else {
                output += "<option value='${project.id}'>${project.name}</option>"
            }
        }

        out << output
    }

    /**
     * Builds a link to a given tutorial.
     * @attr tutorial the tutorial to link to
     * @attr tutorialId the id of the tutorial to link to (if tutorial is not provided)
     * @attr hideLinkIcon flag to determine when to show an external link icon.
     * @attr linkOnly if set to true, returns only the URL of the tutorial.
     */
    def tutorialLink = { attrs, body ->
        Tutorial tutorial = attrs.tutorial as Tutorial ?: null
        if (!tutorial && attrs.tutorialId) {
            tutorial = Tutorial.get(attrs.tutorialId as Long)
        }
        if (!tutorial) return

        def hideLinkIcon = Boolean.parseBoolean(attrs.hideLinkIcon as String)
        def linkOnly = Boolean.parseBoolean(attrs.linkOnly as String)
        if (linkOnly) {
            out << tutorialService.getTutorialUrl(tutorial)
        } else {
            def mb = new MarkupBuilder(out)
            mb.a([href: tutorialService.getTutorialUrl(tutorial), target: "_blank"]) {
                if (!hideLinkIcon) {
                    mkp.yieldUnescaped("&nbsp;<span title='Open tutorial in new window' class='bi bi-box-arrow-up-right' aria-hidden='true'></span>&nbsp;")
                }
                mkp.yieldUnescaped(body())
            }
        }
    }

    def externalLinkIcon = { attrs, body ->
        out << "<a href=\"${attrs.href}\" target=\"_blank\" rel=\"noopener noreferrer\" title=\"${attrs.title ?: 'External link'}\">"
        out << "<img src='${resource(dir: 'images', file: 'external_link.svg')}' alt='Open in new window' />"
        out << "</a>"
    }

    /**
     * Displays a warning if the project is archived or inactive
     * @attr projectId The project instance
     * @attr archived Optional flag to indicate if the project is archived (overrides project instance value)
     * @attr inactive Optional flag to indicate if the project is inactive (overrides project instance value)
     */
    def archivedOrInactiveProjectWarning = { attrs, body ->
        // TODO - Add option to style with label badges.
        Boolean archived = attrs.containsKey('archived') ? Boolean.parseBoolean(String.valueOf(attrs.archived)) : null
        Boolean inactive = attrs.containsKey('inactive') ? Boolean.parseBoolean(String.valueOf(attrs.inactive)) : null

        if (archived == null || inactive == null) {
            Project project = attrs.projectId ? Project.get(attrs.projectId as Long) : null
            if (archived == null) archived = project?.archived
            if (inactive == null) inactive = project?.inactive
        }

        if (archived || inactive) {
            out << "("
            if (archived) {
                out << "Archived"
            }
            if (archived && inactive) {
                out << " / "
            }
            if (inactive) {
                out << "Inactive"
            }
            out << ")"
        }
    }

    /**
     * Displays a gravatar image for a user or email address.  If the user has no gravatar, a default image is displayed.
     * @attr user The user instance to get the gravatar for
     * @attr email The email address to get the gravatar for (overrides user instance)
     * @attr size The size of the gravatar image (default 80)
     * @attr cssClass The CSS class to apply to the image (default 'gravatar-image')
     * @attr defaultImage The default image to use if the user has no gravatar (default '404')
     * @attr rating The rating of the gravatar image (default 'g')
     * @attr addLink If true, adds a link to the gravatar website around the image (default false)
     */
    def gravatarImage = { attrs, body ->
        def user = attrs.user as User
        def email = attrs.email ?: user?.email
        def size = attrs.size as Integer ?: 80
        def cssClass = attrs.cssClass ?: 'gravatar-image'
        def defaultImage = attrs.defaultImage ?: '404'
        def rating = attrs.rating ?: 'g'
        def addLink = attrs.addLink ?: false
        def gravatarUrl = "https://www.gravatar.com/avatar/${email?.trim()?.toLowerCase()?.encodeAsMD5()}?s=${size}&r=${rating}"
        if (defaultImage && defaultImage != '404') {
            gravatarUrl += "&d=${URLEncoder.encode(defaultImage, 'UTF-8')}"
        } else {
            gravatarUrl += "&d=404"
        }
        def noAvatar = false
        // Check if the gravatar URL returns a 404, if so, use the default image instead
        try {
            def connection = new URL(gravatarUrl).openConnection()
            connection.setRequestMethod("HEAD")
            connection.connect()
            if (connection.responseCode == 404) {
                noAvatar = true
            }
        } catch (Exception e) {
            log.error("Error checking gravatar URL: ${e.message}")
            noAvatar = true
        }
        if (!noAvatar) {
            if (addLink) {
                out << "<a href=\"https://gravatar.com/\" target=\"_blank\" rel=\"noopener noreferrer\" title=\"To customise your avatar, register your email address at gravatar.com...\">"
            }
            out << "<img src=\"${gravatarUrl}\" alt=\"Gravatar image\" width=\"${size}\" height=\"${size}\" alt=\"Gravatar Image\" aria-label=\"Gravatar Image\" class=\"${cssClass}\"/>"
            if (addLink) {
                out << "</a>"
            }
        } else {
            if (addLink) {
                out << "<a href=\"https://gravatar.com/\" target=\"_blank\" rel=\"noopener noreferrer\" title=\"To customise your avatar, register your email address at gravatar.com...\">"
            }
            def initials = user?.getInitials() ?: 'VU' // VU = Volunteer User
            // If initials have 2 wide characters, use a smaller font size

            def fontClass = "default-avatar"
            def paddingClass = "p-2"
            if (size < 50) {
                fontClass = "fs-6"
                paddingClass = "p-1"
            }
            if (size < 40) {
                fontClass = "fs-7"
                paddingClass = "p-1"
            }

            out << "<div class=\"${paddingClass} bg-danger rounded text-white me-3\" style=\"container-type: inline-size; width: ${size}px; height: ${size}px; display: grid; place-items: center; font-weight: bold;\">"
            out << "<span class='${fontClass}'>${user?.getInitials() ?: 'VU'}</span>" // VU = Volunteer User
            out << "</div>"
            if (addLink) {
                out << "</a>"
            }
        }
    }

    /**
     * Displays a text description of the user's rank percentile based on their rank and total number of users.
     * @attr rank The user's rank (1-based)
     * @attr total The total number of users
     */
    def rankPercentile = { attrs, body ->
        def rank = (attrs.rank as String)?.replaceAll(",", "")?.toInteger()
        def total = (attrs.total as String)?.replaceAll(",", "")?.toInteger()
        if (rank && total) {
            def percentile = (1 - ((rank - 1) / total)) * 100
            // Options: Top 1%, Top 5%, Top 10%, Top 25%, Top 50%, blank if lower than 50%
            if (percentile >= 99.5) {
                out << "Top 0.5% contributor"
            } else if (percentile >= 99) {
                out << "Top 1% contributor"
            } else if (percentile >= 95) {
                out << "Top 5% contributor"
            } else if (percentile >= 90) {
                out << "Top 10% contributor"
            } else if (percentile >= 75) {
                out << "Top 25% contributor"
            } else if (percentile >= 50) {
                out << "Top 50% contributor"
            } else {
                out << ""
            }
        } else {
            out << "N/A"
        }
    }

    def returnToTopButton = { attrs, body ->
        out << "<button class=\"btn btn-sm btn-outline-secondary float-end\" onclick=\"window.scrollTo({ top: 0, behavior: 'smooth' });\"><i class=\"bi bi-arrow-up\" aria-hidden=\"true\"></i> Return to top</button>"
    }

    def hr = { attrs, body ->
        def size = attrs.size ?: "2"
        out << "<div class=\"border-bottom border-secondary-subtle border-${size} mb-3\"></div>"
    }

    def newsItemContentWithLeadText = { attrs, body ->
        def newsItemId = attrs.newsItemId as long
        def newsItem = NewsItem.get(newsItemId)
        def cssClass = attrs.remove('class')
        def leadTextOnly = Boolean.valueOf(attrs.remove('leadTextOnly') as String) ?: false
        if (newsItem) {
            // Find the first 2 paragraphs of the content to use as lead text, check for <p> tags and if not found, use the first 2 paragraphs separated by double newlines.
            def leadText = ""
            def remainingText = ""
            if (newsItem.content.contains("<p>")) {
                def paragraphs = newsItem.content.split("</p>")
                leadText = paragraphs.take(2).join("</p>")
                remainingText = paragraphs.drop(2).join("</p>")
            } else {
                leadText = newsItem.content.split("\n\n").take(2).join("\n\n")
                remainingText = newsItem.content.split("\n\n").drop(2).join("\n\n")
            }
            out << "<div class=\"lead text-body ${cssClass}\">${leadText}</div>"
            if (!leadTextOnly) {
                out << "${remainingText}"
            }
        } else {
            out << "<p class=\"text-muted\">News item not found.</p>"
        }
    }

    def previousNewsItem = { attrs, body ->
        def newsItemId = attrs.newsItemId as long
        def cssClass = attrs.remove('class')
        def newsItem = NewsItem.get(newsItemId)
        if (newsItem) {
            def previousNewsItem = NewsItem.createCriteria().get {
                lt('dateCreated', newsItem.dateCreated)
                order('dateCreated', 'desc')
                maxResults(1)
            }
            if (previousNewsItem) {
                out << "<a href=\"${createLink(controller: 'newsItem', action: 'show', id: previousNewsItem.id)}\" class=\"${cssClass}\">${body()}</a>"
            } else {
                out << "<a href=\"${createLink(controller: 'newsItem', action: 'index')}\" class=\"${cssClass}\">${body()}</a>"
            }
        } else {
            out << "<a href=\"${createLink(controller: 'newsItem', action: 'index')}\" class=\"${cssClass}\">${body()}</a>"
        }
    }

    def nextNewsItem = { attrs, body ->
        def newsItemId = attrs.newsItemId as long
        def cssClass = attrs.remove('class')
        def newsItem = NewsItem.get(newsItemId)
        if (newsItem) {
            def nextNewsItem = NewsItem.createCriteria().get {
                gt('dateCreated', newsItem.dateCreated)
                order('dateCreated', 'asc')
                maxResults(1)
            }
            if (nextNewsItem) {
                out << "<a href=\"${createLink(controller: 'newsItem', action: 'show', id: nextNewsItem.id)}\" class=\"${cssClass}\">${body()}</a>"
            } else {
                out << "<a href=\"${createLink(controller: 'newsItem', action: 'index')}\" class=\"${cssClass}\">${body()}</a>"
            }
        } else {
            out << "<a href=\"${createLink(controller: 'newsItem', action: 'index')}\" class=\"${cssClass}\">${body()}</a>"
        }
    }

    def searchBox = { attrs, body ->
        def mb = new MarkupBuilder(out)
        def id = attrs.id ?: "searchBox"
        def searchWhat = attrs.searchWhat ?: ""
        def placeholder = attrs.placeholder ?: "Search " + searchWhat
        def formGroupClasses = attrs.formGroupClasses ?: "input-group float-start"
        def value = attrs.value ?: ""
        mb.div(class: formGroupClasses) {
            span(class: "input-group-text bg-white") {
                mkp.yieldUnescaped("<i class=\"bi bi-search\" aria-hidden=\"true\"></i>")
            }
            input(type: "search", class: "form-control", id: id, name: id, placeholder: placeholder, value: value)
        }
        mb.label(class: "visually-hidden", for: id) {
            mkp.yieldUnescaped("Search " + searchWhat)
        }
    }

    /**
     * Renders a sortable table column header without the surrounding <th> tags.  This is useful for when you want to use the g.sortableColumn tag but don't want the <th> tags to be rendered.
     * @attr property REQUIRED The property to sort by
     * @attr title REQUIRED The title of the column
     * @attr params The params to pass to the g.sortableColumn tag
     */
    def sortTableByColumn = { attrs ->
        def sortColumn = g.sortableColumn(property: attrs.property, title: attrs.title, params: attrs.params)
        // Move the th css classes to a span tag so that the column can be styled without the th tag
        sortColumn = sortColumn.replaceAll(/<th([^>]*)>/, '<span$1>')
        sortColumn = sortColumn.replaceAll(/<\/th>/, '</span>')
        // Add the class 'ms-2' to the span tag's existing classes so that the sort icon is aligned with the column title
        sortColumn = sortColumn.replaceAll(/class="([^"]*)"/) { fullMatch, existingClasses ->
            def newClasses = existingClasses + " ms-2"
            return "class=\"${newClasses}\""
        }

        out << sortColumn
    }

}