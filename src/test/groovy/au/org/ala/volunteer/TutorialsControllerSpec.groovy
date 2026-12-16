package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile
import org.apache.pdfbox.pdmodel.PDDocument
import org.apache.pdfbox.pdmodel.PDPage
import spock.lang.Specification

class TutorialsControllerSpec extends Specification implements ControllerUnitTest<TutorialsController>, DataTest {

    def setup() {
        mockDomains(Institution, Tutorial, Project)
    }

    def "institution admins are limited to their institutions for an unselected or selected filter"() {
        given:
        def first = institution('First')
        def second = institution('Second')
        def other = institution('Other')
        tutorial('First tutorial', first)
        tutorial('Second tutorial', second)
        tutorial('Other tutorial', other)
        tutorial('DigiVol tutorial', null)
        controller.userService = userService(false, [first, second])
        controller.tutorialService = new TutorialService()
        if (selection == 'first') params.institutionFilter = first.id.toString()
        if (selection == 'other') params.institutionFilter = other.id.toString()
        if (selection == 'invalid') params.institutionFilter = 'invalid'

        when:
        controller.manage()

        then:
        model.tutorialList*.name == expected
        model.tutorialListSize == expected.size()

        where:
        selection | expected
        null      | ['First tutorial', 'Second tutorial']
        'first'   | ['First tutorial']
        'other'   | []
        'invalid' | []
    }

    def "an empty institution list never means all tutorials"() {
        given:
        tutorial('DigiVol tutorial', null)
        tutorial('Other tutorial', institution('Other'))
        controller.userService = userService(false, [])
        controller.tutorialService = new TutorialService()

        when:
        controller.manage()

        then:
        model.tutorialList == []
        model.tutorialListSize == 0
    }

    def "a stale session institution filter cannot expand access"() {
        given:
        def allowed = institution('Allowed')
        def other = institution('Other')
        tutorial('Other tutorial', other)
        session[TutorialsController.SESSION_KEY_TUTORIAL_FILTER] = [institutionFilter: other.id.toString()]
        controller.userService = userService(false, [allowed])
        controller.tutorialService = new TutorialService()

        when:
        controller.manage()

        then:
        model.tutorialList == []
        model.tutorialListSize == 0
    }

    def "institution filters, search and pagination apply together"() {
        given:
        def allowed = institution('Allowed')
        def other = institution('Other')
        tutorial('Matching one', allowed)
        tutorial('Matching two', allowed)
        tutorial('Matching inactive', allowed, false)
        tutorial('Different', allowed)
        tutorial('Matching other', other)
        controller.userService = userService(false, [allowed])
        controller.tutorialService = new TutorialService()
        params.q = 'Matching'
        params.statusFilter = 'active'
        params.max = 1
        params.offset = 1

        when:
        controller.manage()

        then:
        model.tutorialList*.name == ['Matching two']
        model.tutorialListSize == 2
    }

    def "reset clears the stored institution filter without widening access"() {
        given:
        def allowed = institution('Allowed')
        def other = institution('Other')
        tutorial('Allowed tutorial', allowed)
        tutorial('Other tutorial', other)
        session[TutorialsController.SESSION_KEY_TUTORIAL_FILTER] = [institutionFilter: other.id.toString()]
        controller.userService = userService(false, [allowed])
        controller.tutorialService = new TutorialService()
        params.reset = 'true'

        when:
        controller.manage()

        then:
        model.tutorialList*.name == ['Allowed tutorial']
        !params.reset
    }

    def "users without institution administration access are forbidden"() {
        given:
        controller.userService = Stub(UserService) {
            isInstitutionAdmin() >> false
        }

        when:
        controller.manage()

        then:
        response.status == 403
    }

    def "institution admins cannot request DigiVol or migration tutorials"() {
        given:
        controller.userService = userService(false, [])
        params[mode] = 'true'

        when:
        controller.manage()

        then:
        response.status == 403

        where:
        mode << ['digivolTutorials', 'migrate']
    }

    def "site admins can view all tutorials or only filtered DigiVol tutorials"() {
        given:
        def institution = institution('First')
        tutorial('Institution tutorial', institution)
        tutorial('DigiVol active', null)
        tutorial('DigiVol inactive', null, false)
        controller.userService = userService(true, [])
        controller.tutorialService = new TutorialService()
        if (digivol) {
            params.digivolTutorials = 'true'
            params.statusFilter = 'active'
            params.q = 'DigiVol'
        }

        when:
        controller.manage()

        then:
        model.tutorialList*.name == expected
        model.tutorialListSize == expected.size()
        model.digivolTutorials == digivol

        where:
        digivol | expected
        false   | ['Institution tutorial', 'DigiVol active', 'DigiVol inactive']
        true    | ['DigiVol active']
    }

    def "site admins can filter by institution"() {
        given:
        def first = institution('First')
        def second = institution('Second')
        tutorial('First tutorial', first)
        tutorial('Second tutorial', second)
        tutorial('DigiVol tutorial', null)
        controller.userService = userService(true, [])
        controller.tutorialService = new TutorialService()
        params.institutionFilter = first.id.toString()

        when:
        controller.manage()

        then:
        model.tutorialList*.name == ['First tutorial']
        model.tutorialListSize == 1
    }

    def "site admins can request migration mode"() {
        given:
        controller.userService = userService(true, [])
        controller.tutorialService = Mock(TutorialService)
        params.migrate = 'true'

        when:
        controller.manage()

        then:
        1 * controller.tutorialService.getTutorialsForManagement(null, null, _, false, true) >>
                [tutorialList: [], count: 0]
    }

    def "tutorial actions reject unauthorized institutions and DigiVol tutorials before applying request data"() {
        given:
        def allowed = institution('Allowed')
        def other = institution('Other')
        def original = tutorial('Original', tutorialInstitution == 'other' ? other : null)
        controller.userService = userService(false, [allowed])
        controller.tutorialService = Mock(TutorialService)
        params.id = original.id
        params.verifyId = original.id
        params.name = 'Tampered'
        params.institution = [id: allowed.id]
        params.institutionId = allowed.id
        params.isActive = false
        request.method = 'POST'

        when:
        controller."$action"()

        then:
        if (action in ['edit', 'update']) {
            assert view == '/notPermitted'
        } else {
            assert response.status == 403
        }
        0 * controller.tutorialService._
        Tutorial.get(original.id).name == 'Original'
        Tutorial.get(original.id).institution == original.institution
        Tutorial.get(original.id).isActive

        where:
        [action, tutorialInstitution] << [
                ['edit', 'update', 'delete', 'toggleTutorialStatus'],
                ['other', 'digivol']
        ].combinations()
    }

    def "authorized users can perform tutorial actions"() {
        given:
        def allowed = institution('Allowed')
        def original = tutorial('Original', digivol ? null : allowed)
        controller.userService = userService(siteAdmin, [allowed])
        controller.tutorialService = Stub(TutorialService) {
            getTutorialUrl(_) >> '/tutorial.pdf'
            getDisplayDescription(_) >> 'Description'
        }
        params.id = original.id
        params.verifyId = original.id
        params.institutionId = allowed.id
        params.name = 'Updated'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', '', 'application/pdf', new byte[0]))

        when:
        controller."$action"()

        then:
        if (action == 'edit') {
            assert view == '/tutorials/edit'
            assert model.tutorial.id == original.id
        } else if (action == 'update') {
            assert Tutorial.get(original.id).name == 'Updated'
        } else if (action == 'delete') {
            assert flash.message == 'Tutorial deleted successfully'
        } else {
            assert !Tutorial.get(original.id).isActive
        }

        where:
        [action, role] << [
                ['edit', 'update', 'delete', 'toggleTutorialStatus'],
                ['institution', 'site', 'siteDigivol']
        ].combinations()
        siteAdmin = role != 'institution'
        digivol = role == 'siteDigivol'
    }

    def "updates cannot move a tutorial to an unauthorized or missing institution"() {
        given:
        def allowed = institution('Allowed')
        def other = institution('Other')
        def original = tutorial('Original', allowed)
        controller.userService = userService(false, [allowed])
        controller.tutorialService = Mock(TutorialService)
        params.id = original.id
        params.institutionId = destination == 'other' ? other.id : destination
        params.name = 'Tampered'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', '', 'application/pdf', new byte[0]))

        when:
        controller.update()

        then:
        view == '/notPermitted'
        0 * controller.tutorialService._
        Tutorial.get(original.id).institution == allowed
        Tutorial.get(original.id).name == 'Original'

        where:
        destination << ['other', '', '999999']
    }

    def "updates can move a tutorial to another institution the user administers"() {
        given:
        def first = institution('First')
        def second = institution('Second')
        def original = tutorial('Original', first)
        controller.userService = userService(false, [first, second])
        controller.tutorialService = Mock(TutorialService)
        params.id = original.id
        params.institutionId = second.id
        params.name = 'Updated'
        params.migrate = 'false'
        params.projectLink = ['1']
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', '', 'application/pdf', new byte[0]))

        when:
        controller.update()

        then:
        0 * controller.tutorialService._
        Tutorial.get(original.id).institution.id == second.id
        Tutorial.get(original.id).name == 'Updated'
        response.redirectedUrl.startsWith('/tutorials/manage')
    }

    def "institution admins cannot use migration mode on their tutorials"() {
        given:
        def allowed = institution('Allowed')
        def original = tutorial('Original', allowed)
        controller.userService = userService(false, [allowed])
        controller.tutorialService = Mock(TutorialService)
        params.id = original.id
        params.migrate = 'true'
        params.institutionId = allowed.id
        params.name = 'Tampered'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', '', 'application/pdf', new byte[0]))

        when:
        controller."$action"()

        then:
        view == '/notPermitted'
        0 * controller.tutorialService._
        Tutorial.get(original.id).name == 'Original'

        where:
        action << ['edit', 'update']
    }

    def "tutorial creation rejects unauthorized or missing institutions without uploading"() {
        given:
        def allowed = institution('Allowed')
        def other = institution('Other')
        controller.userService = userService(false, [allowed])
        controller.tutorialService = Mock(TutorialService)
        params.institutionId = destination == 'other' ? other.id : destination
        params.name = 'New tutorial'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', 'tutorial.pdf', 'application/pdf', 'pdf'.bytes))

        when:
        controller.save()

        then:
        response.status == 403
        0 * controller.tutorialService._
        Tutorial.count() == 0

        where:
        destination << ['other', '', null, '999999', 'invalid']
    }

    def "site admins cannot create site-wide tutorials with an invalid institution ID"() {
        given:
        controller.userService = userService(true, [])
        controller.tutorialService = Mock(TutorialService)
        params.institutionId = destination
        params.name = 'New tutorial'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', 'tutorial.pdf', 'application/pdf', 'pdf'.bytes))

        when:
        controller.save()

        then:
        response.status == 400
        0 * controller.tutorialService._
        Tutorial.count() == 0

        where:
        destination << ['999999', 'invalid']
    }

    def "authorized administrators can create institution and DigiVol tutorials"() {
        given:
        def allowed = institution('Allowed')
        controller.userService = userService(siteAdmin, [allowed])
        controller.tutorialService = Mock(TutorialService)
        params.institutionId = digivol ? '' : allowed.id
        params.name = 'New tutorial'
        request.method = 'POST'
        def pdf = new ByteArrayOutputStream()
        new PDDocument().withCloseable { document ->
            document.addPage(new PDPage())
            document.save(pdf)
        }
        request.addFile(new MockMultipartFile('tutorialFile', 'tutorial.pdf', 'application/pdf', pdf.toByteArray()))

        when:
        controller.save()

        then:
        1 * controller.tutorialService.uploadTutorialFile(_) >> new File('tutorial.pdf')
        1 * controller.tutorialService.generateTutorialFilename(_) >> null
        Tutorial.count() == 1
        Tutorial.list().first().institution?.id == (digivol ? null : allowed.id)
        flash.message == 'Tutorial uploaded successfully'

        where:
        siteAdmin | digivol
        false     | false
        true      | false
        true      | true
    }

    def "disguised PDF is rejected before creating a tutorial"() {
        given:
        def allowed = institution('Allowed')
        controller.userService = userService(false, [allowed])
        controller.tutorialService = Mock(TutorialService)
        params.institutionId = allowed.id
        params.name = 'New tutorial'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', 'tutorial.pdf', 'application/pdf', '<html>payload</html>'.bytes))

        when:
        controller.save()

        then:
        0 * controller.tutorialService._
        Tutorial.count() == 0
        flash.message == UploadValidation.INVALID_PDF
    }

    def "users without institution administration access cannot create tutorials"() {
        given:
        controller.userService = Stub(UserService) {
            isInstitutionAdmin() >> false
        }
        controller.tutorialService = Mock(TutorialService)
        params.name = 'New tutorial'
        request.method = 'POST'
        request.addFile(new MockMultipartFile('tutorialFile', 'tutorial.pdf', 'application/pdf', 'pdf'.bytes))

        when:
        controller.save()

        then:
        response.status == 403
        0 * controller.tutorialService._
        Tutorial.count() == 0
    }

    private Institution institution(String name) {
        new Institution(name: name, contactName: 'Contact', contactEmail: 'contact@example.org',
                isApproved: true).save(failOnError: true)
    }

    private Tutorial tutorial(String name, Institution institution, boolean active = true) {
        new Tutorial(name: name, filename: "${name}.pdf", institution: institution,
                isActive: active, projects: []).save(failOnError: true)
    }

    private UserService userService(boolean siteAdmin, List<Institution> institutions) {
        Stub(UserService) {
            isInstitutionAdmin() >> true
            isSiteAdmin() >> siteAdmin
            getAdminInstitutionList() >> institutions
            isInstitutionAdmin(_ as Institution) >> { Institution institution -> institutions.contains(institution) }
        }
    }
}
