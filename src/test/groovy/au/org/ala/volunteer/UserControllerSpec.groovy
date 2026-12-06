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
}
