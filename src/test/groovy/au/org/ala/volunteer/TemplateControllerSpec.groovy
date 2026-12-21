package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import groovy.json.JsonOutput
import org.springframework.mock.web.MockMultipartFile

//import grails.test.mixin.Mock
//import grails.test.mixin.TestFor
import spock.lang.Specification

//@TestFor(TemplateController)
//@Mock(Template)
class TemplateControllerSpec extends Specification implements ControllerUnitTest<TemplateController>, DataTest {

    boolean admin = false
    boolean institutionAdmin = false
    boolean canEdit = false

    void setup() {
        mockDomains(Template, TemplateField)
        def userServiceStub = Stub(UserService) {
            isAdmin() >> admin
            isInstitutionAdmin() >> { institutionAdmin }
        }

        controller.userService = userServiceStub
        controller.externalEditorService = Stub(ExternalEditorService) {
            providers() >> [:]
        }
        controller.templateService = Stub(TemplateService) {
            getTemplatePermissions(_) >> { [canEdit: canEdit] }
            getAvailableTemplateViews() >> ['available']
            getAvailableTemplateViews(_) >> ['available']
        }
    }

    def "invalid template creation preserves the view choices"() {
        given:
        institutionAdmin = true
        params.name = ''
        request.method = 'POST'

        when:
        controller.save()

        then:
        view == '/template/create'
        model.templateInstance.errors.hasFieldErrors('name')
        model.availableViews == ['available']
    }

    def "external template creation only accepts approved providers"() {
        given:
        institutionAdmin = true
        controller.externalEditorService = Stub(ExternalEditorService) {
            providers() >> [approved: [:]]
            isConfigured('approved') >> true
        }
        params.name = 'External'
        params.viewName = ExternalEditorService.VIEW_NAME
        params.externalProvider = provider
        request.method = 'POST'

        when:
        controller.save()

        then:
        (Template.count() == 1) == accepted
        if (accepted) {
            assert Template.list().first().viewParams.externalProvider == 'approved'
        } else {
            assert model.templateInstance.errors.hasFieldErrors('viewParams')
        }

        where:
        provider   | accepted
        'approved' | true
        'unknown'  | false
    }

    def "stale template edits retain their model and report a global error"() {
        given:
        def template = new Template(name: 'Template').save(failOnError: true)
        template.version = 2
        template.projects = [] as Set
        institutionAdmin = true
        canEdit = true
        params.id = template.id
        params.version = '1'
        request.method = 'POST'

        when:
        controller.update()

        then:
        view == '/template/edit'
        model.templateInstance.errors.globalErrorCount == 1
        !model.templateInstance.errors.hasFieldErrors('version')
        model.availableViews == ['available']
        model.fields == []
        model.projectUsageList == [:]
    }

    def "Test a user without Admin permission cannot save a template"() {
        when:"The save action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.save()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Test a user without Admin permission cannot update a template"() {
        when:"The update action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.update()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Test a user without Admin permission cannot clone a template"() {
        when:"The cloneTemplate action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.cloneTemplate()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Reordering persists consecutive indices for #indices"() {
        given:
        def template = new Template(name: 'Reorder test').save(failOnError: true)
        def fields = [7, null, 7, 20].collect { createField(template, it) }
        def otherTemplate = new Template(name: 'Other template').save(failOnError: true)
        def otherField = createField(otherTemplate, 10)
        institutionAdmin = true
        canEdit = true
        params.id = template.id
        def orderedIds = indices.collect { fields[it].id }
        postOrder([fieldIds: orderedIds.collect { it.toString() }])

        when:
        controller.reorderFields()

        then:
        response.status == 200
        response.contentType.startsWith('application/json')
        response.json.fields*.id == orderedIds.collect { it.toString() }
        response.json.fields*.displayOrder == [1, 2, 3, 4]
        orderedIds.collect { TemplateField.get(it).displayOrder } == [1, 2, 3, 4]
        TemplateField.get(otherField.id).displayOrder == 10

        where:
        indices << [[3, 0, 1, 2], [1, 2, 3, 0], [0, 2, 1, 3], [0, 1, 2, 3]]
    }

    def "Manage fields returns the persisted order after reordering"() {
        given:
        def template = new Template(name: 'Reload test').save(failOnError: true)
        def fields = [1, 2, 3].collect { createField(template, it) }
        institutionAdmin = true
        canEdit = true
        params.id = template.id
        def orderedIds = fields.reverse()*.id
        postOrder([fieldIds: orderedIds])
        controller.reorderFields()
        response.reset()
        request.method = 'GET'

        when:
        def result = controller.manageFields()

        then:
        result.fields*.id == orderedIds
        result.fields*.displayOrder == [1, 2, 3]
    }

    def "Reordering requires institution admin and template edit access"() {
        given:
        def template = new Template(name: 'Protected template').save(failOnError: true)
        def field = createField(template, 5)
        institutionAdmin = hasInstitutionAccess
        canEdit = hasEditAccess
        params.id = template.id
        postOrder([fieldIds: [field.id]])

        when:
        controller.reorderFields()

        then:
        response.status == 403
        response.json.message
        TemplateField.get(field.id).displayOrder == 5

        where:
        hasInstitutionAccess | hasEditAccess
        false                | true
        true                 | false
    }

    def "Reordering a missing template returns not found"() {
        given:
        institutionAdmin = true
        params.id = 999
        postOrder([fieldIds: []])

        when:
        controller.reorderFields()

        then:
        response.status == 404
        response.json.message == 'Template not found.'
    }

    def "Reordering rejects #description without updating any fields"() {
        given:
        def template = new Template(name: 'Validation test').save(failOnError: true)
        def fields = [8, 12].collect { createField(template, it) }
        def otherTemplate = new Template(name: 'Other template').save(failOnError: true)
        def foreignField = createField(otherTemplate, 15)
        institutionAdmin = true
        canEdit = true
        params.id = template.id
        postOrder(payload(fields*.id, foreignField.id))

        when:
        controller.reorderFields()

        then:
        response.status == expectedStatus
        response.contentType.startsWith('application/json')
        response.json.message
        fields.collect { TemplateField.get(it.id).displayOrder } == [8, 12]
        TemplateField.get(foreignField.id).displayOrder == 15

        where:
        description           | expectedStatus | payload
        'missing list'        | 400            | { ids, foreign -> [:] }
        'non-list IDs'        | 400            | { ids, foreign -> [fieldIds: '1,2'] }
        'non-object JSON'     | 400            | { ids, foreign -> ids }
        'invalid ID'          | 400            | { ids, foreign -> [fieldIds: [ids[0], 'abc']] }
        'null ID'             | 400            | { ids, foreign -> [fieldIds: [ids[0], null]] }
        'fractional ID'       | 400            | { ids, foreign -> [fieldIds: [ids[0], 1.5]] }
        'negative ID'         | 400            | { ids, foreign -> [fieldIds: [ids[0], -1]] }
        'out-of-range ID'     | 400            | { ids, foreign -> [fieldIds: [ids[0], '9223372036854775808']] }
        'duplicate IDs'       | 400            | { ids, foreign -> [fieldIds: [ids[0], ids[0]]] }
        'missing field'       | 409            | { ids, foreign -> [fieldIds: [ids[0]]] }
        'foreign field'       | 409            | { ids, foreign -> [fieldIds: [ids[0], foreign]] }
        'unknown field'       | 409            | { ids, foreign -> [fieldIds: [ids[0], 999]] }
        'empty list'          | 409            | { ids, foreign -> [fieldIds: []] }
    }

    def "Reordering rejects malformed JSON #body"() {
        given:
        def template = new Template(name: 'Malformed JSON test').save(failOnError: true)
        def field = createField(template, 6)
        institutionAdmin = true
        canEdit = true
        params.id = template.id
        request.method = 'POST'
        request.contentType = 'application/json'
        request.content = body.getBytes('UTF-8')

        when:
        controller.reorderFields()

        then:
        response.status == 400
        response.json.message
        TemplateField.get(field.id).displayOrder == 6

        where:
        body << ['{"fieldIds":', '']
    }

    def "Reordering is POST only"() {
        given:
        request.method = 'GET'

        when:
        controller.reorderFields()

        then:
        response.status == 405
    }

    def "importFieldsFromCSV rejects disallowed mime types"() {
        given:
        def template = new Template(name: 'Upload template').save(failOnError: true)
        institutionAdmin = true
        canEdit = true
        controller.templateFieldService = Mock(TemplateFieldService)
        params.id = template.id.toString()
        request.addFile(new MockMultipartFile('uploadFile', 'fields.gif', 'image/gif', 'not-csv'.bytes))

        when:
        controller.importFieldsFromCSV()

        then:
        0 * controller.templateFieldService.importFieldsFromCSV(_, _)
        flash.message == UploadValidation.INVALID_CSV
        response.redirectedUrl?.startsWith('/template/manageFields')
    }

    def "uploadSpotterFile rejects disallowed mime types for image uploads"() {
        given:
        institutionAdmin = true
        request.addFile(new MockMultipartFile('animal', 'animal.gif', 'image/gif', 'image-bytes'.bytes))

        when:
        controller.uploadSpotterFile()

        then:
        response.status == 400
        response.json.error == UploadValidation.INVALID_IMAGE
    }

    def "uploadSpotterFile rejects disguised #type files"() {
        given:
        institutionAdmin = true
        controller.fileUploadService = Mock(FileUploadService)
        params.fileType = type
        request.addFile(new MockMultipartFile('animal', filename, mimeType, '<html>payload</html>'.bytes))

        when:
        controller.uploadSpotterFile()

        then:
        0 * controller.fileUploadService._
        response.status == 400
        response.json.error == expected

        where:
        type     | filename    | mimeType     | expected
        'image'  | 'image.png' | 'image/png'  | UploadValidation.INVALID_IMAGE
        'audio'  | 'audio.mp3' | 'audio/mpeg' | UploadValidation.INVALID_AUDIO
    }

    private void postOrder(Object payload) {
        request.method = 'POST'
        request.contentType = 'application/json'
        request.content = JsonOutput.toJson(payload).getBytes('UTF-8')
    }

    private TemplateField createField(Template template, Integer order) {
        new TemplateField(template: template, displayOrder: order, fieldType: DarwinCoreField.institutionID,
                category: FieldCategory.none, type: FieldType.text).save(failOnError: true)
    }
}
