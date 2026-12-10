package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile

//import grails.test.mixin.Mock
//import grails.test.mixin.TestFor
import spock.lang.Specification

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

    def "featured image upload passes the file to the project service"() {
        given:
        def project = new Project(name: 'Test').save(validate: false)
        def projectService = Mock(ProjectService)
        controller.projectService = projectService
        params.id = project.id.toString()
        params.featuredImageCopyright = 'Attribution'
        request.addFile(new MockMultipartFile('featuredImage', "image.${extension}", mimeType, 'image bytes'.bytes))

        when:
        controller.uploadFeaturedImage()

        then:
        1 * projectService.isAdminForProject(project) >> true
        1 * projectService.setFeaturedImage(project, _) >> { Project p, InputStream input ->
            assert input.bytes == 'image bytes'.bytes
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
        request.addFile(new MockMultipartFile('featuredImage', 'image.jpg', 'image/jpeg', 'image bytes'.bytes))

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
}
