package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile
import spock.lang.Specification

import javax.imageio.ImageIO
import java.awt.image.BufferedImage

class LandingPageAdminControllerSpec extends Specification implements ControllerUnitTest<LandingPageAdminController>, DataTest {

    def setup() {
        mockDomains(LandingPage)
        controller.projectTypeService = Stub(ProjectTypeService) {
            getEnabledProjectTypes() >> []
        }
    }

    void "failed save retains validation errors in the chained #action model"() {
        given:
        def landingPage = existing ? createLandingPage(null) : new LandingPage(enabled: true)
        landingPage.shortUrl = 'invalid url'
        landingPage.validate()

        when:
        controller.save(landingPage)

        then:
        flash.chainModel.landingPageInstance.is(landingPage)
        flash.chainModel.landingPageInstance.errors.hasFieldErrors('shortUrl')
        response.redirectedUrl.contains("/admin/landingPage/${action}")

        where:
        existing | action
        false    | 'create'
        true     | 'edit'
    }

    void "create keeps chained values and errors instead of resetting defaults"() {
        given:
        def landingPage = new LandingPage(title: 'Pending', enabled: true, numberOfContributors: 5)
        landingPage.errors.rejectValue('title', 'test.invalid', 'Invalid title')
        flash.chainModel = [landingPageInstance: landingPage]

        when:
        def result = controller.create()

        then:
        result.landingPageInstance.is(landingPage)
        result.landingPageInstance.numberOfContributors == 5
        result.landingPageInstance.errors.hasFieldErrors('title')
    }

    void "edit prefers the chained invalid instance over a freshly bound instance"() {
        given:
        def chained = createLandingPage(null)
        chained.errors.rejectValue('title', 'test.invalid', 'Invalid title')
        flash.chainModel = [landingPageInstance: chained]
        def bound = new LandingPage(title: 'Freshly bound')

        when:
        def result = controller.edit(bound)

        then:
        result.landingPageInstance.is(chained)
        result.landingPageInstance.errors.hasFieldErrors('title')
    }

    void "uploadImage clears hero image when clear action is submitted"() {
        given:
        def landingPage = createLandingPage('existing.png')
        def fileUploadService = Mock(FileUploadService)
        controller.fileUploadService = fileUploadService
        params.id = landingPage.id.toString()
        params.actionParam = 'clear-hero'

        when:
        controller.uploadImage()

        then:
        0 * fileUploadService._
        LandingPage.get(landingPage.id).landingPageImage == null
        flash.message == 'Image removed.'
        response.redirectedUrl == "/admin/landingPage/editImage/${landingPage.id}"
    }

    void "uploadImage stores image when upload action is submitted with a file"() {
        given:
        def landingPage = createLandingPage('existing.png')
        def fileUploadService = Mock(FileUploadService)
        controller.fileUploadService = fileUploadService
        params.id = landingPage.id.toString()
        params.actionParam = 'save-hero'
        def image = new ByteArrayOutputStream()
        ImageIO.write(new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB), 'png', image)
        request.addFile(new MockMultipartFile('heroImage', 'hero.png', 'image/png', image.toByteArray()))

        when:
        controller.uploadImage()

        then:
        1 * fileUploadService.uploadImage('landingPage', _) >> new File('uploaded.png')
        LandingPage.get(landingPage.id).landingPageImage == 'uploaded.png'
        flash.message == 'Image uploaded.'
        response.redirectedUrl == "/admin/landingPage/editImage/${landingPage.id}"
    }

    void "uploadImage rejects disallowed mime types"() {
        given:
        def landingPage = createLandingPage('existing.png')
        def fileUploadService = Mock(FileUploadService)
        controller.fileUploadService = fileUploadService
        params.id = landingPage.id.toString()
        params.actionParam = 'save-hero'
        request.addFile(new MockMultipartFile('heroImage', 'hero.gif', 'image/gif', 'image-bytes'.bytes))

        when:
        controller.uploadImage()

        then:
        0 * fileUploadService.uploadImage(_, _)
        LandingPage.get(landingPage.id).landingPageImage == 'existing.png'
        flash.message == UploadValidation.INVALID_IMAGE
        response.redirectedUrl == "/admin/landingPage/editImage/${landingPage.id}"
    }

    void "uploadImage shows message and does not upload when no file is selected"() {
        given:
        def landingPage = createLandingPage('existing.png')
        def fileUploadService = Mock(FileUploadService)
        controller.fileUploadService = fileUploadService
        params.id = landingPage.id.toString()
        params.actionParam = 'save-hero'

        when:
        controller.uploadImage()

        then:
        0 * fileUploadService.uploadImage(_, _)
        LandingPage.get(landingPage.id).landingPageImage == 'existing.png'
        flash.message == 'Select an image before uploading.'
        response.redirectedUrl == "/admin/landingPage/editImage/${landingPage.id}"
    }

    private LandingPage createLandingPage(String imageName) {
        new LandingPage(
                title: 'Test landing page',
                shortUrl: "test-${System.nanoTime()}",
                enabled: true,
                landingPageImage: imageName
        ).save(flush: true, failOnError: true)
    }
}
