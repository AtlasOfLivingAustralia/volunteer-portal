package au.org.ala.volunteer

import com.google.common.base.Stopwatch
import com.google.common.base.Strings
import grails.converters.JSON
import grails.gorm.transactions.Transactional
import org.elasticsearch.action.search.SearchType
import org.springframework.dao.DataIntegrityViolationException

import java.text.DecimalFormat
import java.util.regex.Pattern

import static org.springframework.http.HttpStatus.NO_CONTENT

class UserController {

    static allowedMethods = [save: "POST", update: "POST", delete: "POST", recalculateScores: "POST"]

    def taskService
    def userService
    def forumService
    def authService
    def fullTextIndexService
    def fieldService
    def achievementService

    static final ALA_HARVESTABLE = '''{
  "constant_score": {
    "filter": {
      "and": [
        { "term": { "project.harvestableByAla": true } },
        { "term": { "transcriptions.fullyTranscribedBy": "${userId}" } }
      ]
    }
  }
}'''

    static final SPECIES_AGG_TEMPLATE = '''
{
  "fields": {
    "nested": {
      "path": "fields"
    },
    "aggs": {
      "speciesfields" : {
        "filter" : { "term" : { "fields.name" : "scientificName" } },
        "aggs" : {
          "species" : {
            "terms" : { "field" : "fields.value", "size": 0 }
          }
        }
      }
    }
  }
}
'''


    def index() {
        redirect(action: "adminList", params: params)
    }

    def myStats() {
      userService.registerCurrentUser()
      def currentUser = userService.currentUserId
      def userInstance = User.findByUserId(currentUser)
      redirect(action: "show", id: userInstance.id, params: params )
    }

    /**
     * Lists users with an opt-out record.
     */
    def listOptOut() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }
        //params.max = Math.min(params.max ? params.int('max') : 20, 100)

        def userList = UserOptOut.list(params)
        def userListCount = UserOptOut.list().size()

        [userList: userList, userListCount: userListCount]
    }

    /**
     * Deletes a user's opt-out record.
     * @param userOptOut the opt-out record to delete.
     */
    @Transactional
    def deleteOptOut(UserOptOut userOptOut) {
        if (!userOptOut || !userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }
        def name = userOptOut.user.displayName
        userOptOut.delete(flush: true, failOnError: true)
        flash.message = message(code: 'optout.deleted.message', args: [name]) as String
        redirect(action: 'listOptOut')
    }

    /**
     * Adds a new user opt-out request.
     */
    @Transactional
    def addUserOptOut() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }

        def userId = params.userId?.toString()
        def user = User.findByUserId(userId)

        if (!user) {
            log.error("Add user opt-out: No user found for ${params.userId}")
            flash.message = message(code: 'default.not.found.message',
                     args: [message(code: 'user.label', default: 'User'), userId]) as String
            redirect(action: 'listOptOut')
            return
        }

        UserOptOut opt = new UserOptOut(user: user)
        opt.dateCreated = new Date()
        log.debug("New opt-out: ${opt}")
        opt.save(failOnError: true, flush: true)

        flash.message = message(code: 'optout.created.message', args: [user.displayName]) as String
        redirect(action: 'listOptOut')
    }

    def adminList() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }
        params.max = Math.min(params.max ? params.int('max') : 25, 100)
        if (!params.sort) {
            // set default sort and order
            params.sort = params.sort ? params.sort : "lastName" //"transcribedCount"
            params.order = "asc"
        }

        def userList
        def totalCount = 0

        def closure = {
            if (params.q) {
                or {
                    ilike("displayName", '%' + params.q + '%')
                    ilike("email", '%' + params.q + '%')
                }
            }
            if (params.labelFilter) {
                and {
                    labels {
                        eq("id", params.long('labelFilter'))
                    }
                }
            }
            if (params.scoreFilter == 'withScore') {
                or {
                    gt('transcribedCount', 0)
                    gt('validatedCount', 0)
                }
            } else if (params.scoreFilter == 'noScore') {
                and {
                    or {
                        le('transcribedCount', 0)
                        isNull('transcribedCount')
                    }
                    or {
                        le('validatedCount', 0)
                        isNull('validatedCount')
                    }
                }
            }
        }

        userList = User.createCriteria().list(params) {
            closure.delegate = delegate
            closure()
        } as List

        def countResult = User.createCriteria().get {
            closure.delegate = delegate
            closure()
            projections {
                countDistinct('id')
            }
        }
        totalCount = countResult

        def currentUser = userService.currentUserId

        LabelCategory userCategory = LabelCategory.findByName('user')
        def userLabels = Label.findAllByCategory(userCategory)

        [userInstanceList: userList, userInstanceTotal: totalCount, currentUser: currentUser, userLabels: userLabels]
    }

    /**
     * AJAX endpoint for listing all matching users
     * @return
     */
    def listUsersForJson() {
        if (!userService.isInstitutionAdmin()) {
            render status: 403
            return
        }

        def term = params.term as String
        // decode the term if it has been encoded by the browser (e.g. spaces replaced with %20)
        term = URLDecoder.decode(term, "UTF-8")

        def search = "%${term}%"
        def users = User.withCriteria {
            or {
                ilike 'displayName', search
                ilike 'email', search
            }
            order "displayName", "asc"
        } as List<User>

        // Don't divulge email addresses.
        def userList = users.collect { user ->
            def obfuscatedEmail = user.email ? user.email.replaceAll(/(?<=.).(?=[^@]*?.@)/, '*') : null
            if (obfuscatedEmail.contains('*')) {
                // If the email has been obfuscated, only show 5 asterisks, regardless of how many characters were replaced.
                obfuscatedEmail = obfuscatedEmail.replaceAll(/\*+/, '*****')
            }
            [id: user.id, userId: user.userId, displayName: "${user.displayName} (${obfuscatedEmail})"]
        }

        render userList as JSON
    }

    def unreadValidatedTasks() {
        def projId = params.long('projId')
        def project = null
        if (projId) {
            project = Project.get(projId)
        }
        def userId = params.get('userId', userService.currentUser?.userId)
        def results = [count: taskService.countUnreadValidatedTasks(project, userId)]
        respond(results)
    }

    /**
     * Displays the User notebook.
     * @param user the user to display
     */
    def show(User user) {
        def currentUser = userService.currentUserId
        def filter = params.filter as String

        if (!user) {
            flash.message = message(code: 'default.not.found.message',
                    args: [message(code: 'user.label', default: 'User'), params.id]) as String
            render(view: '/notPermitted')
            return
        }

        def project = null
        if (params.projectId) {
            project = Project.get(params.long('projectId'))
        }

        def achievements = user.achievementAwards
        def achievementList = achievementService.getAchievementsWithCounts(true, user)
        def score = WebUtils.formatNumberWithCommas(userService.getUserScore(user))
        def transcribedScore = WebUtils.formatNumberWithCommas(user.transcribedCount ?: 0)
        def validatedScore = WebUtils.formatNumberWithCommas(user.validatedCount ?: 0)

        Stopwatch sw = Stopwatch.createStarted()
        def taskList = [:]
        if (currentUser && (currentUser == user.userId)) {
            taskList = taskService.getNotebookTaskList(filter, user, project,
                    params.int('offset', 0), params.int('max', 15),
                    params.sort as String, params.order as String)
        }
        sw.stop()
        log.debug("User.show()#taskList ${sw.toString()}")

        Map myModel = [
                userInstance         : user,
                currentUser          : currentUser,
                project              : project,
                achievements         : achievements,
                achievementList      : achievementList,
                score                : score,
                transcribedScore     : transcribedScore,
                validatedScore       : validatedScore,
                viewTaskList         : taskList.viewList,
                totalMatchingTasks   : taskList.totalMatchingTasks,
                isValidator          : userService.isValidator(project),
                isAdmin              : userService.isAdmin()
        ]

        // render(view: 'show', model: userService.appendNotebookFunctionalityToModel(myModel))
        render(view: 'notebook', model: userService.appendNotebookFunctionalityToModel(myModel))
    }

    def edit() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }

        def user = User.get(params.int("id"))

        if (!user) {
            flash.message = message(code: 'default.not.found.message',
                     args: [message(code: 'user.label', default: 'User'), params.id]) as String
            redirect(action: "adminList")
            return
        }

        return editModel(user)
    }

    private Map editModel(User user) {
        def roles = userService.getRoleInfoForUser(user)
        def category = LabelCategory.findByName('user')
        def userLabelList = Label.findAllByCategory(category)

        return [userInstance: user, roles: roles, userDetails: authService.getUserForUserId(user.getUserId()), userLabelList: userLabelList]
    }

    @Transactional
    def recalculateScores() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }

        def user = User.get(params.long('id'))
        if (!user) {
            flash.message = message(code: 'default.not.found.message',
                    args: [message(code: 'user.label', default: 'User'), params.id]) as String
            redirect(action: 'adminList')
            return
        }

        user.transcribedCount = Math.toIntExact(Transcription.countByFullyTranscribedBy(user.userId))
        user.validatedCount = Math.toIntExact(Task.countByFullyValidatedBy(user.userId))
        user.save(flush: true, failOnError: true)

        flash.message = message(code: 'user.scores.recalculated', default: 'User scores recalculated.') as String
        redirect(action: 'edit', id: user.id)
    }

    @Transactional
    def addUserLabel(User user) {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }

        def label = Label.findById(params['tag'])
        if (!label) {
            flash.message = message(code: 'default.not.found.message',
                    args: [message(code: 'default.label.label', default: 'Tag'), params.id]) as String
            redirect(action: "edit", params: [id: params.id])
            return
        }

        user.labels.add(label)
        user.save(flush: true, failOnError: true)

        flash.message = message(code: 'user.label.added', args: [label.value]) as String
        redirect(action: "edit", params: [id: params.id])
    }

    @Transactional
    def deleteLabel () {
        def userId = params['userId']
        if (userId.isLong()) {
            def user = User.findById(userId.toLong())
            def labels = user.labels
            def labelIdToRemove = params['selectedLabelId']
            if (labelIdToRemove && labelIdToRemove.isLong()) {
                user.labels = labels.grep {label ->
                    label.id != labelIdToRemove.toLong()
                }
                user.save(flush: true)
                render status: NO_CONTENT
            }
        }
    }

    @Transactional
    def update() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }

        def user = User.get(params.long('id'))
        def currentUser = userService.currentUserId
        if (user && currentUser && (userService.isAdmin() || currentUser == user.userId)) {
            if (params.version) {
                def version = params.version.toLong()
                if (user.version > version) {
                    user.errors.reject("default.optimistic.locking.failure",
                            [message(code: 'user.label', default: 'User')] as Object[],
                            "Another user has updated this User while you were editing")
                    render(view: "edit", model: editModel(user))
                    return
                }
            }
            //user.properties = params
            bindData(user, params)
            if (!user.hasErrors() && user.save(flush: true)) {
                flash.message = message(code: 'default.updated.message',
                         args: [message(code: 'user.label', default: 'User'), user.id]) as String
                redirect(action: "show", id: user.id)
            }
            else {
                render(view: "edit", model: editModel(user))
            }
        }
        else {
            flash.message = message(code: 'default.not.found.message',
                     args: [message(code: 'user.label', default: 'User'), params.id]) as String
            redirect(action: "adminList")
        }
    }

    @Transactional
    def delete() {
        if (!userService.isAdmin()) {
            render(view: '/notPermitted')
            return
        }

        def user = User.get(params.long('id'))
        def currentUser = userService.currentUserId
        if (user && currentUser && userService.isAdmin()) {
            try {
                user.delete(flush: true)
                flash.message = message(code: 'default.deleted.message',
                         args: [message(code: 'user.label', default: 'User'), params.id]) as String
                redirect(action: "adminList")
            } catch (DataIntegrityViolationException e) {
                String message = message(code: 'default.not.deleted.message',
                          args: [message(code: 'user.label', default: 'User'), params.id]) as String
                flash.message = message
                log.error(message, e)
                redirect(action: "show", id: params.id)
            }
        } else {
            flash.message = message(code: 'default.not.found.message',
                     args: [message(code: 'user.label', default: 'User'), params.id]) as String
            redirect(action: "adminList")
        }
    }

    private def sortUserRoles (def userInstance) {
        return userInstance.userRoles.sort {a, b ->
            a.role.name <=> b.role.name ?: a.project?.name <=> b.project?.name ?: a.institution?.name <=> b.institution?.name
        }
    }

    def notebook() {
        userService.registerCurrentUser()
        def user = userService.currentUser
        if (params.int("id")) {
            user = User.get(params.int("id"))
        }

        if (!user) {
            //flash.message = "User not found!"
            render(view: "/notPermitted")
            return
        }

        forward(action: 'show', id: user.id)
    }

    def ajaxGetPoints() {
        Stopwatch sw = Stopwatch.createStarted()
        def userInstance = User.get(params.int("id"))
        sw.stop()
        log.debug("ajaxGetPoints| User.get(): ${sw.toString()}")
        sw.reset().start()

        Long taskCount = Transcription.countByFullyTranscribedBy(userInstance.userId)
        sw.stop()
        log.debug("ajaxGetPoints| Transcription.countByFullyTranscribedBy(): ${sw.toString()}")
        sw.reset().start()

        final query = """
{
    "query": {
        "bool": {
            "must": [
                {
                    "term": { 
                        "transcriptions.fullyTranscribedBy": "${userInstance.userId}" 
                    }
                },
                {
                    "term": { 
                        "fields.name": "decimalLongitude" 
                    }
                },
                {
                    "term": { 
                        "fields.name": "decimalLatitude" 
                    }
                }
            ]
        }
    }
}"""
        // Elastic Search max value.
        final int MAX_SEARCH = 10000
        def searchResponse = fullTextIndexService.rawSearch(query, SearchType.QUERY_THEN_FETCH, MAX_SEARCH, fullTextIndexService.rawResponse)
        sw.stop()
        log.debug("ajaxGetPoints| fullTextIndexService.rawSearch(): ${sw.toString()}")
        sw.reset().start()

        // Regex for detecting traditional latitude/longitude. We will convert to decimal for Google Maps.
        def regex = Pattern.compile(/(((\d+)°)?)(((\d+)')?)(((\d+)")?)([NnSsEeWw])/)

        def data = searchResponse.hits.hits.collect { hit ->
            def field = hit.source['fields']

            def pt = field.findAll { value ->
                value['name'] == 'decimalLongitude' || value['name'] == 'decimalLatitude'
            }.collectEntries { value ->
                //def dVal = value['value'] as String
                def dVal = fieldService.convertLocationToDecimal(value['value'] as String)
                log.debug("ajaxGetPoints| dVal: ${value['value']}")

                if (value['name'] == 'decimalLongitude') {
                    [lng: dVal]
                } else {
                    [lat: dVal]
                }
            }
            pt.put('taskId', hit.source['id'])
            pt
        }

        sw.stop()
        log.debug("ajaxGetPoints| generateResults: ${sw.toString()}")

        render(data as JSON)
    }

    /**
     * Converts a string value to a BigDecimal, returning 0 if the value isn't parseable.
     * @param input the value to convert
     * @return a BigDecimal or 0 if null/empty.
     */
    def getBigDecimalFromString(String input) {
        if (!Strings.isNullOrEmpty(input) && !input.equalsIgnoreCase("null")) {
            return new BigDecimal(input.toInteger().intValue())
        } else {
            return new BigDecimal(0)
        }
    }

}
