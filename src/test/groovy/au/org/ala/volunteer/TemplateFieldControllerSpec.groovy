package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest

//import grails.test.mixin.Mock
//import grails.test.mixin.TestFor
import spock.lang.Specification

//@TestFor(TemplateFieldController)
//@Mock(TemplateField)
class TemplateFieldControllerSpec extends Specification implements ControllerUnitTest<TemplateFieldController>, DataTest {

    boolean admin = false

    void setup() {
        mockDomains(TemplateField, ValidationRule)
        def userServiceStub = Stub(UserService) {
            isAdmin() >> admin
            isInstitutionAdmin() >> { admin }
        }

        controller.userService = userServiceStub
    }

    def "stale edits retain validation choices and report a global error"() {
        given:
        admin = true
        def field = new TemplateField().save(validate: false, flush: true)
        field.version = 2
        new ValidationRule(name: 'Rule').save(failOnError: true)
        params.id = field.id
        params.version = '1'
        request.method = 'POST'

        when:
        controller.update()

        then:
        view == '/templateField/edit'
        model.templateFieldInstance.errors.globalErrorCount == 1
        !model.templateFieldInstance.errors.hasFieldErrors('version')
        model.validationRules == ['', 'Rule']
    }

    def "Test a user without Admin permission cannot save a template field"() {
        when:"The save action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.save()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Test a user without Admin permission cannot update a template field"() {
        when:"The update action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.update()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Test a user without Admin permission cannot delete a template field"() {
        when:"The delete action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.delete()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }
}
