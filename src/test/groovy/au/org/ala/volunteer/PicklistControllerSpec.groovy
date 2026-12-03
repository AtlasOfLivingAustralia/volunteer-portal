package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile

//import grails.test.mixin.Mock
//import grails.test.mixin.TestFor
import spock.lang.Specification

//@TestFor(PicklistController)
//@Mock(Picklist)
class PicklistControllerSpec extends Specification implements ControllerUnitTest<PicklistController>, DataTest {

    boolean admin = false
    boolean institutionAdmin = false

    void setup() {
        mockDomain(Picklist)
        def userServiceStub = Stub(UserService) {
            isAdmin() >> { admin }
            isInstitutionAdmin() >> { institutionAdmin }
        }

        controller.userService = userServiceStub
    }

    def "Test a user without Admin permission cannot save a picklist"() {
        when:"The save action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.save()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Test a user without Admin permission cannot delete a picklist"() {
        when:"The delete action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.delete()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "uploadCsvFile rejects disallowed mime types"() {
        given:
        institutionAdmin = true
        request.addFile(new MockMultipartFile('picklistFile', 'items.gif', 'image/gif', 'not-csv'.bytes))
        params.picklistId = '1'

        when:
        controller.uploadCsvFile()

        then:
        flash.message == 'The file must be one of: [text/plain, text/csv, application/octet-stream, application/vnd.ms-excel]'
        response.redirectedUrl == '/picklist/manage?picklistId=1'
    }

    def "uploadCsvFile rejects missing files"() {
        given:
        institutionAdmin = true
        params.picklistId = '1'

        when:
        controller.uploadCsvFile()

        then:
        flash.message == 'File missing or invalid. Make sure you select an upload file first!'
        response.redirectedUrl == '/picklist/manage?picklistId=1'
    }
}
