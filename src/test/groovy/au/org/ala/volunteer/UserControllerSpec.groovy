package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification

class UserControllerSpec extends Specification implements ControllerUnitTest<UserController>, DataTest {

    def setup() {
        mockDomains(User, Label, LabelCategory)
        controller.userService = Stub(UserService) {
            isAdmin() >> true
            getCurrentUserId() >> 'admin'
            getRoleInfoForUser(_) >> []
        }
        controller.authService = [getUserForUserId: { String userId -> [userId: userId] }]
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
}
