package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile
import spock.lang.Specification

import javax.imageio.ImageIO
import java.awt.image.BufferedImage

class FrontPageControllerSpec extends Specification implements ControllerUnitTest<FrontPageController>, DataTest {

    def setup() {
        mockDomains(FrontPage, Project)
        controller.userService = Stub(UserService) {
            isAdmin() >> true
        }
        new FrontPage().save(failOnError: true, flush: true)
        params.systemMessage = ''
        params.heroImageAttribution = ''
        params.numberOfContributors = '10'
    }

    void "invalid front page input is returned with field errors"() {
        given:
        params.systemMessage = 'x' * 256
        params.heroImageAttribution = 'y' * 256
        params.numberOfContributors = '21'

        when:
        controller.save()

        then:
        view == '/frontPage/edit'
        model.frontPage.errors.hasFieldErrors('systemMessage')
        model.frontPage.errors.hasFieldErrors('heroImageAttribution')
        model.frontPage.errors.hasFieldErrors('numberOfContributors')
        model.frontPage.errors.getFieldErrors('systemMessage').size() == 1
        model.frontPage.errors.getFieldErrors('heroImageAttribution').size() == 1
        !response.redirectedUrl
    }

    void "zero contributors is retained rather than replaced by the default"() {
        given:
        params.numberOfContributors = '0'

        when:
        controller.save()

        then:
        FrontPage.instance().numberOfContributors == 0
        response.redirectedUrl == '/frontPage/edit'
    }

    void "non-numeric contributor count is returned as a field error"() {
        given:
        params.numberOfContributors = 'not a number'

        when:
        controller.save()

        then:
        view == '/frontPage/edit'
        model.frontPage.errors.hasFieldErrors('numberOfContributors')
        !response.redirectedUrl
    }

    void "front page hero rejects disguised images"() {
        given:
        controller.fileUploadService = Mock(FileUploadService)
        params['save-hero'] = 'Upload'
        request.addFile(new MockMultipartFile('heroImage', 'image.png', 'image/png', '<html>payload</html>'.bytes))

        when:
        controller.uploadHeroImage()

        then:
        0 * controller.fileUploadService._
        flash.message == UploadValidation.INVALID_IMAGE
        response.redirectedUrl == '/frontPage/edit'
    }

    void "front page logo batch rejects all files when one is invalid"() {
        given:
        controller.fileUploadService = Mock(FileUploadService)
        def image = new ByteArrayOutputStream()
        ImageIO.write(new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB), 'png', image)
        request.addFile(new MockMultipartFile('logos', 'valid.png', 'image/png', image.toByteArray()))
        request.addFile(new MockMultipartFile('logos', 'invalid.png', 'image/png', '<html>payload</html>'.bytes))

        when:
        controller.addLogoImage()

        then:
        0 * controller.fileUploadService._
        flash.message == UploadValidation.INVALID_IMAGE
        response.redirectedUrl == '/frontPage/edit'
    }
}
