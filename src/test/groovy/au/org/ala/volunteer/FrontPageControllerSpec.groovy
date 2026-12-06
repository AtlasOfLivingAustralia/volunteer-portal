package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification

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
}
