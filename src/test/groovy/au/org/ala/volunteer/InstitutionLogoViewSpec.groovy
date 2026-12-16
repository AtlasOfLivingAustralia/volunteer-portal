package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.taglib.TagLibUnitTest
import spock.lang.Specification

class InstitutionLogoViewSpec extends Specification implements TagLibUnitTest<VolunteerTagLib>, DataTest {

    void "renders the logo upload form on the page"() {
        given:
        mockDomain(Institution)
        tagLib.institutionService = Stub(InstitutionService) {
            getLogoImageUrl(_) >> '/logo.png'
            hasLogoImage(_) >> hasLogo
        }
        def template = new File('grails-app/views/institutionAdmin/logo.gsp').text
        def institution = new Institution(name: 'Test institution')
        institution.id = 42
        def footer = template.split('<content tag="pageFooter">')[1].split('</content>')[0]

        when:
        def html = applyTemplate(template, [institutionInstance: institution])
        def footerHtml = applyTemplate(footer, [institutionInstance: institution])

        then:
        html.contains('name="uploadLogoImageForm"')
        html.contains('multipart/form-data')
        html.contains('uploadInstitutionImage')
        html.contains('name="id" value="42"')
        html.contains('name="imageType" value="logo"')
        html.contains('name="imagefile"')
        html.contains('accept="image/jpeg,image/png"')
        footerHtml.contains('form="uploadLogoImageForm"')
        footerHtml.contains('clearLogoImage') == hasLogo
        !html.contains('bvp.showModal')

        where:
        hasLogo << [true, false]
    }
}
