package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import au.com.bytecode.opencsv.CSVReader
import org.springframework.mock.web.MockMultipartFile
import java.io.StringReader

//import grails.test.mixin.Mock
//import grails.test.mixin.TestFor
import spock.lang.Specification

//@TestFor(PicklistController)
//@Mock(Picklist)
class PicklistControllerSpec extends Specification implements ControllerUnitTest<PicklistController>, DataTest {

    boolean admin = false
    boolean institutionAdmin = false

    void setup() {
        mockDomains(Picklist, PicklistItem)
        def userServiceStub = Stub(UserService) {
            isAdmin() >> { admin }
            isInstitutionAdmin() >> { institutionAdmin }
        }

        controller.userService = userServiceStub
        controller.picklistService = Spy(PicklistService) {
            replaceItems(_, _, _) >> {}
        }
        String.metaClass.toCsvReader = { ->
            new CSVReader(new StringReader(delegate as String))
        }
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
        def existing = new Picklist(name: 'scientificName').save(validate: false, flush: true)
        request.addFile(new MockMultipartFile('picklistFile', 'items.gif', 'image/gif', 'not-csv'.bytes))
        params.picklistId = existing.id.toString()

        when:
        controller.uploadCsvFile()

        then:
        flash.message == UploadValidation.INVALID_CSV
        response.redirectedUrl.startsWith('/picklist/manage?')
        response.redirectedUrl.contains("picklistId=${existing.id}")
    }

    def "uploadCsvFile rejects disguised HTML before replacing picklist items"() {
        given:
        institutionAdmin = true
        def existing = new Picklist(name: 'scientificName').save(validate: false, flush: true)
        controller.picklistService = Mock(PicklistService)
        request.addFile(new MockMultipartFile('picklistFile', 'items.csv', 'text/csv', '<html>payload</html>'.bytes))
        params.picklistId = existing.id.toString()

        when:
        controller.uploadCsvFile()

        then:
        0 * controller.picklistService.replaceItems(_, _, _)
        flash.message == UploadValidation.INVALID_CSV
        response.redirectedUrl.startsWith('/picklist/manage?')
    }

    def "uploadCsvFile rejects missing files"() {
        given:
        institutionAdmin = true
        def existing = new Picklist(name: 'scientificName').save(validate: false, flush: true)
        params.picklistId = existing.id.toString()

        when:
        controller.uploadCsvFile()

        then:
        flash.message == 'File missing or invalid. Make sure you select an upload file first!'
        response.redirectedUrl.startsWith('/picklist/manage?')
        response.redirectedUrl.contains("picklistId=${existing.id}")
    }

    def "download redirects to manage when picklist is missing"() {
        given:
        institutionAdmin = true
        request.contentType = FORM_CONTENT_TYPE
        request.method = 'POST'
        params.picklistId = '999'

        when:
        controller.download()

        then:
        response.redirectedUrl.startsWith('/picklist/manage?')
        response.redirectedUrl.contains('picklistId=999')
    }

    def "picklistsForInstitution returns only matching institution picklists"() {
        given:
        institutionAdmin = true
        def alpha = new Picklist(name: 'Alpha').save(validate: false, flush: true)
        def beta = new Picklist(name: 'Beta').save(validate: false, flush: true)
        new PicklistItem(picklist: alpha, value: 'a1', institutionCode: 'INST1').save(validate: false, flush: true)
        new PicklistItem(picklist: beta, value: 'b1', institutionCode: 'INST2').save(validate: false, flush: true)
        params.institutionCode = 'INST1'

        when:
        controller.picklistsForInstitution()

        then:
        response.json.picklists*.uiLabel == ['Alpha']
    }

    def "picklistsForInstitution with blank institution returns null-institution picklists"() {
        given:
        institutionAdmin = true
        def alpha = new Picklist(name: 'Alpha').save(validate: false, flush: true)
        new Picklist(name: 'Beta').save(validate: false, flush: true)
        new PicklistItem(picklist: alpha, value: 'a1', institutionCode: null).save(validate: false, flush: true)
        params.institutionCode = ''

        when:
        controller.picklistsForInstitution()

        then:
        response.json.picklists*.uiLabel == ['Alpha']
    }

    def "picklistCsv returns csv data for selected picklist and institution"() {
        given:
        institutionAdmin = true
        def alpha = new Picklist(name: 'Alpha').save(validate: false, flush: true)
        new PicklistItem(picklist: alpha, value: 'value-1', key: 'key-1', institutionCode: null).save(validate: false, flush: true)
        params.picklistId = alpha.id.toString()
        params.institutionCode = ''

        when:
        controller.picklistCsv()

        then:
        response.json.success == true
        response.json.csvData.contains('value-1,key-1')
    }

    def "uploadCsvData uses existing picklist when pending matches existing name and classifier"() {
        given:
        institutionAdmin = true
        def existing = new Picklist(name: 'scientificName', fieldTypeClassifier: 'plants').save(validate: false, flush: true)
        def picklistServiceMock = Mock(PicklistService)
        controller.picklistService = picklistServiceMock
        request.contentType = FORM_CONTENT_TYPE
        request.method = 'POST'
        params.picklist = "species-a\n"
        params.pendingPicklistName = 'scientificName'
        params.pendingPicklistClassifier = 'plants'
        params.institutionCode = ''

        when:
        controller.uploadCsvData()

        then:
        1 * picklistServiceMock.replaceItems(existing.id, _, null)
        response.redirectedUrl == "/picklist/loadcsv?picklistId=${existing.id}&institutionCode="
    }

    def "uploadCsvData creates picklist when pending does not exist"() {
        given:
        institutionAdmin = true
        def picklistServiceMock = Mock(PicklistService)
        controller.picklistService = picklistServiceMock
        request.contentType = FORM_CONTENT_TYPE
        request.method = 'POST'
        params.picklist = "species-a\n"
        params.pendingPicklistName = 'scientificName'
        params.pendingPicklistClassifier = 'birds'
        params.institutionCode = ''

        when:
        controller.uploadCsvData()
        def created = Picklist.findByNameAndFieldTypeClassifier('scientificName', 'birds')

        then:
        created != null
        1 * picklistServiceMock.replaceItems(_ as Long, _, null)
        response.redirectedUrl == "/picklist/loadcsv?picklistId=${created.id}&institutionCode="
    }

    def "uploadCsvFile creates picklist when pending does not exist"() {
        given:
        institutionAdmin = true
        def picklistServiceMock = Mock(PicklistService)
        controller.picklistService = picklistServiceMock
        request.contentType = FORM_CONTENT_TYPE
        request.method = 'POST'
        request.addFile(new MockMultipartFile('picklistFile', 'items.csv', 'text/csv', 'species-a,key-a\n'.bytes))
        params.pendingPicklistName = 'scientificName'
        params.pendingPicklistClassifier = 'mammals'
        params.institutionCode = ''

        when:
        controller.uploadCsvFile()
        def created = Picklist.findByNameAndFieldTypeClassifier('scientificName', 'mammals')

        then:
        created != null
        1 * picklistServiceMock.replaceItems(_ as Long, _, null)
        response.redirectedUrl == "/picklist/loadcsv?picklistId=${created.id}&institutionCode="
    }
}
