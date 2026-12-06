package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification

class ValidationRuleControllerSpec extends Specification implements ControllerUnitTest<ValidationRuleController>, DataTest {

    def setup() {
        mockDomain(ValidationRule)
        controller.userService = Stub(UserService) {
            isAdmin() >> true
        }
    }

    void "invalid new rule is returned to the create form with its errors"() {
        given:
        params.name = ''

        when:
        controller.update()

        then:
        view == '/validationRule/edit'
        model.isNew
        model.rule.errors.hasFieldErrors('name')
    }
}
