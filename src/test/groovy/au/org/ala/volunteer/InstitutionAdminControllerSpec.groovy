package au.org.ala.volunteer

import grails.gsp.PageRenderer
import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile

//import grails.test.mixin.*
import spock.lang.*

import javax.imageio.ImageIO
import java.awt.image.BufferedImage

//@TestFor(InstitutionAdminController)
//@Mock([Institution, Project])
class InstitutionAdminControllerSpec extends Specification implements ControllerUnitTest<InstitutionAdminController>, DataTest {

    boolean admin = true

    def populateValidParams(params) {
        assert params != null
        // TODO: Populate valid properties like...
        //params["name"] = 'someValidName'
        params['name'] = 'name'
        params['contactName'] = 'contactName'
        params['contactEmail'] = 'contact@email.com'
        params['contactPhone'] = 'contactPhone'
        params['collectoryUid'] = 'collectoryUid'
        params['shortDescription'] = 'shortDescription'
        params['description'] = 'description'
        params['acronym'] = 'ACR'
        params['websiteUrl'] = 'http://website.url'
        params['imageCaption'] = 'imageCaption'
        params['themeColour'] = '#000000'
    }

    def setup() {
        mockDomains(Institution, Project)
        def userServiceStub = Stub(UserService) {
            isInstitutionAdmin() >> admin
            isInstitutionAdmin(_) >> admin
            isSiteAdmin() >> false
            getAdminInstitutionList() >> []
        }
        controller.userService = userServiceStub

        def institutionServiceStub = Stub(InstitutionService)
        controller.institutionService = institutionServiceStub
        InstitutionService.metaClass.'static'.NOTIFICATION_APPLICATION = "foo"

        def groovyPageRenderer
        groovyPageRenderer = Mock(PageRenderer)
        controller.groovyPageRenderer = groovyPageRenderer
        groovyPageRenderer.render(_) >> "<html>foo</html>"
    }

    void "Test the index action returns the correct model"() {

        when:"The index action is executed"
            controller.index()

        then:"The model is correct"
            !model.institutionInstanceList
            model.institutionInstanceCount == 0
    }

    void "Test the save action correctly persists an instance"() {

        when:"The save action is executed with an invalid instance"
            params['entry'] = 'APPLY'
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'POST'
            def institution = new Institution()
            institution.validate()
            controller.save(institution)

        then:"The application view is rendered again with the correct model"
            model.institutionInstance!= null
            view == 'apply'

        when:"The save action is executed with a valid instance"
            response.reset()
            populateValidParams(params)
            institution = new Institution(params)

            controller.save(institution)

        then:"A redirect is issued to the show action"
            response.redirectedUrl == '/institution/applyConfirm?id=1'
            Institution.count() == 1
    }

    void "Test that the edit action returns the correct model"() {
        when:"The edit action is executed with a null domain"
            controller.edit(null)

        then:"A 404 error is returned"
            response.status == 404

        when:"A domain instance is passed to the edit action"
            populateValidParams(params)
            def institution = new Institution(params)
            controller.edit(institution)

        then:"A model is populated containing the domain instance"
            model.institutionInstance == institution
    }

    void "Test that the logo action returns the approved institution"() {
        given:
            populateValidParams(params)
            def institution = new Institution(params)
            institution.isApproved = true

        when:
            controller.logo(institution)

        then:
            model.institutionInstance == institution
    }

    void "Test the update action performs an update on a valid domain instance"() {
        when:"Update is called for a domain instance that doesn't exist"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'PUT'
            controller.update(null)

        then:"A 404 error is returned"
            response.redirectedUrl == '/admin/institutions/index'
            flash.message != null


        when:"An invalid domain instance is passed to the update action"
            response.reset()
            def institution = new Institution()
            institution.validate()
            controller.update(institution)

        then:"The edit view is rendered again with the invalid instance"
            view == 'edit'
            model.institutionInstance == institution

        when:"A valid domain instance is passed to the update action"
            response.reset()
            populateValidParams(params)
            institution = new Institution(params).save(flush: true)
            controller.update(institution)

        then:"A redirect is issues to the show action"
            response.redirectedUrl == "/admin/institutions/edit/1"
    }

    void "Test the create action is not accessible by non-Site admins"() {
        when:"The create action is executed"
        controller.create()

        then:"The model is correctly created"
            view == '/notPermitted'
    }

    void "Test the create action returns the correct model"() {
        given:"The user is a site admin"
        def userServiceStub = Stub(UserService) {
            isSiteAdmin() >> true
        }

        and:"The spy service is set on the controller"
        controller.userService = userServiceStub

        when:"The create action is executed"
        controller.create()

        then:"The model is correctly created"
        model.institutionInstance!= null
    }

    void "Test that the delete action deletes an instance if it exists"() {
        when:"The delete action is called for a null instance"
            request.contentType = FORM_CONTENT_TYPE
            request.method = 'DELETE'
            controller.delete(null)

        then:"A 404 is returned"
            response.redirectedUrl == '/admin/institutions/index'
            flash.message != null

        when:"A domain instance is created"
            response.reset()
            populateValidParams(params)
            def institution = new Institution(params).save(flush: true)

        then:"It exists"
            Institution.count() == 1

        when:"The domain instance is passed to the delete action"
            controller.delete(institution)

        then:"The instance is deleted"
            Institution.count() == 0
            response.redirectedUrl == '/admin/institutions/index'
            flash.message != null
    }

    void "valid #format image uploads as institution #imageType"() {
        given:
        populateValidParams(params)
        def institution = new Institution(params).save(flush: true, failOnError: true)
        def file = new MockMultipartFile('imagefile', "image.${format}", mimeType, imageBytes(format))
        def institutionService = Mock(InstitutionService)
        controller.institutionService = institutionService
        params.id = institution.id
        params.imageType = imageType
        request.addFile(file)

        when:
        controller.uploadInstitutionImage()

        then:
        1 * institutionService."${method}"(institution, file) >> true
        flash.message == 'Image uploaded'
        response.redirectedUrl == "/admin/institutions/${imageType == 'logo' ? 'logo' : 'edit'}/${institution.id}"

        where:
        format | mimeType     | imageType | method
        'png'  | 'image/png'  | 'logo'    | 'uploadLogoImage'
        'jpg'  | 'image/jpeg' | 'banner'  | 'uploadBannerImage'
        'png'  | 'image/png'  | 'main'    | 'uploadImage'
        'jpg'  | 'image/jpeg' | 'logo'    | 'uploadLogoImage'
    }

    void "invalid image content is rejected for institution #imageType"() {
        given:
        populateValidParams(params)
        def institution = new Institution(params).save(flush: true, failOnError: true)
        def institutionService = Mock(InstitutionService)
        controller.institutionService = institutionService
        params.id = institution.id
        params.imageType = imageType
        request.addFile(new MockMultipartFile('imagefile', filename, mimeType, bytes))

        when:
        controller.uploadInstitutionImage()

        then:
        0 * institutionService._
        flash.message == 'Upload failed: please choose a valid JPEG or PNG image. Renaming a file does not change its format.'
        response.redirectedUrl == "/admin/institutions/${imageType == 'logo' ? 'logo' : 'edit'}/${institution.id}"

        where:
        imageType | filename    | mimeType          | bytes
        'logo'    | 'image.png' | 'image/png'       | '<html>not an image</html>'.bytes
        'banner'  | 'image.jpg' | 'image/jpeg'      | imageBytes('png')
        'main'    | 'image.png' | 'image/png'       | imageBytes('gif')
        'logo'    | 'image.png' | 'image/png'       | Arrays.copyOf(imageBytes('png'), 30)
        'banner'  | 'image.gif' | 'image/gif'       | imageBytes('gif')
    }

    void "empty image upload prompts the user to select a file"() {
        given:
        populateValidParams(params)
        def institution = new Institution(params).save(flush: true, failOnError: true)
        params.id = institution.id
        params.imageType = 'logo'
        request.addFile(new MockMultipartFile('imagefile', '', 'image/png', new byte[0]))

        when:
        controller.uploadInstitutionImage()

        then:
        flash.message == 'Please select a file!'
        response.redirectedUrl == "/admin/institutions/logo/${institution.id}"
    }

    void "storage failure reports that the image was not uploaded"() {
        given:
        populateValidParams(params)
        def institution = new Institution(params).save(flush: true, failOnError: true)
        def institutionService = Mock(InstitutionService)
        controller.institutionService = institutionService
        params.id = institution.id
        params.imageType = 'logo'
        request.addFile(new MockMultipartFile('imagefile', 'logo.png', 'image/png', imageBytes('png')))

        when:
        controller.uploadInstitutionImage()

        then:
        1 * institutionService.uploadLogoImage(institution, _) >> false
        flash.message == 'Failed to upload image. Please try again.'
        response.redirectedUrl == "/admin/institutions/logo/${institution.id}"
    }

    private static byte[] imageBytes(String format) {
        def output = new ByteArrayOutputStream()
        assert ImageIO.write(new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB), format, output)
        output.toByteArray()
    }
}
