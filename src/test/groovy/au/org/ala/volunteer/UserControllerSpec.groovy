package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification

class UserControllerSpec extends Specification implements ControllerUnitTest<UserController>, DataTest {

    def setup() {
        mockDomains(User, Label, LabelCategory, Project, Task, Transcription)
        controller.userService = Stub(UserService) {
            isAdmin() >> true
            getCurrentUserId() >> 'admin'
            getRoleInfoForUser(_) >> []
        }
        controller.authService = [getUserForUserId: { String userId -> [userId: userId] }]
    }

    void "user autocomplete returns all name and email matches without exposing emails"() {
        given:
        controller.userService = Stub(UserService) {
            isInstitutionAdmin() >> true
        }
        def users = (1..25).collect { index ->
            new User(userId: "user-${index}", displayName: "Matching user ${index}",
                    email: "user${index}@example.org", created: new Date()).save(failOnError: true)
        }
        def emailMatch = new User(userId: 'email-match', displayName: 'Another user',
                email: 'matching@example.org', created: new Date()).save(failOnError: true)
        new User(userId: 'unrelated', displayName: 'Unrelated user',
                email: 'unrelated@example.org', created: new Date()).save(failOnError: true)
        params.term = 'matching'

        when:
        controller.listUsersForJson()

        then:
        response.json.size() == 26
        response.json*.id as Set == (users*.id + emailMatch.id) as Set
        response.json*.id == (users + emailMatch).sort { it.displayName }*.id
        response.json.find { it.id == users[0].id }.displayName == 'Matching user 1 (u*****1@example.org)'
        response.json.find { it.id == users[9].id }.displayName == 'Matching user 10 (u*****0@example.org)'
        response.json.find { it.id == emailMatch.id }.displayName == 'Another user (m*****g@example.org)'
        response.json.every { result ->
            !(users + emailMatch).any { user -> result.displayName.contains(user.email) }
        }
        response.json.every { it.keySet() == ['id', 'userId', 'displayName'] as Set }
    }

    void "user autocomplete rejects users without institution admin access"() {
        given:
        controller.userService = Stub(UserService) {
            isInstitutionAdmin() >> false
        }
        params.term = 'matching'

        when:
        controller.listUsersForJson()

        then:
        response.status == 403
    }

    void "stale user edit retains its model and reports a global error"() {
        given:
        def user = new User(userId: 'user', email: 'user@example.org', created: new Date()).save(failOnError: true)
        user.version = 2
        params.id = user.id
        params.version = '1'
        request.method = 'POST'

        when:
        controller.update()

        then:
        view == '/user/edit'
        model.userInstance.errors.globalErrorCount == 1
        !model.userInstance.errors.hasFieldErrors('version')
        model.roles == []
        model.userDetails.userId == 'user'
        model.userLabelList == []
    }

    void "recalculation stores exact counts for the selected user's external ID"() {
        given:
        def user = new User(userId: 'target', email: 'user@example.org', created: new Date(),
                transcribedCount: 0, validatedCount: 9).save(failOnError: true)
        def project = new Project()
        def task = new Task(project: project, fullyValidatedBy: 'target').save(validate: false)
        new Task(project: project, fullyValidatedBy: 'other').save(validate: false)
        new Task(project: project).save(validate: false)
        new Transcription(project: project, task: task, fullyTranscribedBy: 'target').save(validate: false)
        new Transcription(project: project, task: task, fullyTranscribedBy: 'target').save(validate: false)
        new Transcription(project: project, task: task, fullyTranscribedBy: 'other').save(validate: false)
        new Transcription(project: project, task: task).save(validate: false)
        params.id = user.id
        params.email = 'changed@example.org'
        request.method = 'POST'

        when:
        controller.recalculateScores()

        then:
        User.get(user.id).transcribedCount == 2
        User.get(user.id).validatedCount == 1
        User.get(user.id).email == 'user@example.org'
        response.redirectedUrl == "/user/edit/${user.id}"
        flash.message
    }

    void "recalculation clears scores when no records match"() {
        given:
        def user = new User(userId: 'target', email: 'user@example.org', created: new Date(),
                transcribedCount: 3, validatedCount: 4).save(failOnError: true)
        params.id = user.id
        request.method = 'POST'

        when:
        controller.recalculateScores()

        then:
        User.get(user.id).transcribedCount == 0
        User.get(user.id).validatedCount == 0
    }

    void "recalculation rejects non-admin users"() {
        given:
        def user = new User(userId: 'target', email: 'user@example.org', created: new Date(),
                transcribedCount: 3, validatedCount: 4).save(failOnError: true)
        controller.userService = Stub(UserService) {
            isAdmin() >> false
        }
        params.id = user.id
        request.method = 'POST'

        when:
        controller.recalculateScores()

        then:
        view == '/notPermitted'
        User.get(user.id).transcribedCount == 3
        User.get(user.id).validatedCount == 4
    }

    void "recalculation handles a missing user"() {
        given:
        params.id = 999
        request.method = 'POST'

        when:
        controller.recalculateScores()

        then:
        response.redirectedUrl == '/user/adminList'
        flash.message
    }

    void "recalculation is POST only"() {
        given:
        request.method = 'GET'

        when:
        controller.recalculateScores()

        then:
        response.status == 405
    }

    void "admin user list can filter users by transcription score"() {
        given:
        def scoredByTranscription = new User(userId: 'transcription', email: 'transcription@example.org',
                transcribedCount: 1, validatedCount: 0, created: new Date()).save(failOnError: true)
        def scoredByValidation = new User(userId: 'validation', email: 'validation@example.org',
                transcribedCount: 0, validatedCount: 2, created: new Date()).save(failOnError: true)
        def noScore = new User(userId: 'none', email: 'none@example.org',
                transcribedCount: 0, validatedCount: 0, created: new Date()).save(failOnError: true)
        def nullScore = new User(userId: 'null', email: 'null@example.org',
                transcribedCount: null, validatedCount: null, created: new Date()).save(failOnError: true)

        when:
        params.scoreFilter = 'withScore'
        def scoredUsers = controller.adminList()

        then:
        scoredUsers.userInstanceList*.id as Set == [scoredByTranscription.id, scoredByValidation.id] as Set
        scoredUsers.userInstanceTotal == 2

        when:
        params.clear()
        params.scoreFilter = 'noScore'
        def usersWithoutScore = controller.adminList()

        then:
        usersWithoutScore.userInstanceList*.id as Set == [noScore.id, nullScore.id] as Set
        usersWithoutScore.userInstanceTotal == 2

        when:
        params.clear()
        def allUsers = controller.adminList()

        then:
        allUsers.userInstanceList*.id as Set == [scoredByTranscription.id, scoredByValidation.id, noScore.id, nullScore.id] as Set
        allUsers.userInstanceTotal == 4
    }

    void "admin user list can sort by last visit"() {
        given:
        def earlier = new User(userId: 'earlier', email: 'earlier@example.org', created: new Date(),
                lastVisit: new Date(1_000)).save(failOnError: true)
        def later = new User(userId: 'later', email: 'later@example.org', created: new Date(),
                lastVisit: new Date(2_000)).save(failOnError: true)
        params.sort = 'lastVisit'
        params.order = 'desc'

        when:
        def result = controller.adminList()

        then:
        result.userInstanceList*.id == [later.id, earlier.id]
    }
}
