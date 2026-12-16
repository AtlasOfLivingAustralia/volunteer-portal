package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile

//import grails.test.mixin.Mock
//import grails.test.mixin.TestFor
import spock.lang.Specification

import javax.imageio.ImageIO
import java.awt.image.BufferedImage

//@TestFor(ProjectController)
//@Mock(Project)
class ProjectControllerSpec extends Specification implements ControllerUnitTest<ProjectController>, DataTest {

    boolean admin = false

    void setup() {
        mockDomain(Project)
        def userServiceStub = Stub(UserService) {
            isAdmin() >> admin
        }

        def projectServiceStub = Stub(ProjectService) {
            isAdminForProject(_) >> admin
        }

        controller.userService = userServiceStub
        controller.projectService = projectServiceStub
    }

    def "Test a user without Admin permission cannot update a project"() {
        when:"The update action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.update()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }

    def "Test a user without Admin permission cannot delete a project"() {
        when:"The delete action is executed with a valid instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'

            controller.delete()

        then: "User is redirected to the home page"
            view == "/notPermitted"
    }


    def "picklist settings show lists only for the saved collection code"() {
        given:
        def project = new Project(name: 'Test', picklistInstitutionCode: code).save(validate: false)
        controller.projectService = Stub(ProjectService) {
            isAdminForProject(_) >> true
        }
        def picklists = [new Picklist(name: 'country', fieldTypeClassifier: 'survey')]
        def picklistService = Mock(PicklistService)
        controller.picklistService = picklistService
        params.id = project.id.toString()

        when:
        def result = controller.editPicklistSettings()

        then:
        1 * picklistService.getInstitutionCodes() >> ['', null, '  ', 'ABC', 'XYZ']
        lookupCount * picklistService.findPicklistsByInstitutionCode('ABC') >> picklists
        result.savedCollectionCode == code
        result.availablePicklists == (code ? picklists : [])
        result.picklistInstitutionCodes == ['ABC', 'XYZ']

        where:
        code  | lookupCount
        'ABC' | 1
        null  | 0
    }

    def "failed picklist update retains details for the previously saved code"() {
        given:
        def project = new Project(name: 'Test', picklistInstitutionCode: 'ABC').save(validate: false)
        controller.projectService = Stub(ProjectService) {
            isAdminForProject(_) >> true
            doesTemplateSupportMultiTranscriptions(_) >> true
            saveProject(_) >> false
        }
        def picklists = [new Picklist(name: 'country')]
        controller.picklistService = Stub(PicklistService) {
            getInstitutionCodes() >> ['', 'ABC', 'XYZ']
            findPicklistsByInstitutionCode('ABC') >> picklists
        }
        params.id = project.id.toString()
        params.formType = Project.EDIT_SECTION_PICKLIST
        params.picklistInstitutionCode = 'XYZ'
        request.method = 'POST'

        when:
        controller.updatePicklistSettings()

        then:
        view == '/project/editPicklistSettings'
        model.savedCollectionCode == 'ABC'
        model.availablePicklists == picklists
        model.picklistInstitutionCodes == ['ABC', 'XYZ']
    }

    def "featured image upload passes the file to the project service"() {
        given:
        def project = new Project(name: 'Test').save(validate: false)
        def projectService = Mock(ProjectService)
        controller.projectService = projectService
        params.id = project.id.toString()
        params.featuredImageCopyright = 'Attribution'
        def bytes = imageBytes(extension)
        request.addFile(new MockMultipartFile('featuredImage', "image.${extension}", mimeType, bytes))

        when:
        controller.uploadFeaturedImage()

        then:
        1 * projectService.isAdminForProject(project) >> true
        1 * projectService.setFeaturedImage(project, _) >> { Project p, InputStream input ->
            assert input.bytes == bytes
        }
        1 * projectService.saveProject(project)
        project.featuredImageCopyright == 'Attribution'
        flash.message == 'Expedition image settings updated.'

        where:
        extension | mimeType
        'jpg'     | 'image/jpeg'
        'png'     | 'image/png'
    }

    def "featured image upload reports a post-publication failure without claiming the upload failed"() {
        given:
        def project = new Project(name: 'Test').save(validate: false)
        def projectService = Mock(ProjectService)
        controller.projectService = projectService
        params.id = project.id.toString()
        params.featuredImageCopyright = 'New attribution'
        request.addFile(new MockMultipartFile('featuredImage', 'image.jpg', 'image/jpeg', imageBytes('jpg')))

        when:
        controller.uploadFeaturedImage()

        then:
        1 * projectService.isAdminForProject(project) >> true
        1 * projectService.setFeaturedImage(project, _) >> {
            throw new FeaturedImagePublishedException('Published', new IOException('cleanup failed'))
        }
        0 * projectService.saveProject(_)
        view == '/project/editBannerImageSettings'
        flash.message.contains('image was published')
        flash.message.contains('copyright text was not saved')
        !flash.message.contains('Failed to upload')
    }

    private static byte[] imageBytes(String format) {
        def output = new ByteArrayOutputStream()
        assert ImageIO.write(new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB), format, output)
        output.toByteArray()
    }
}
