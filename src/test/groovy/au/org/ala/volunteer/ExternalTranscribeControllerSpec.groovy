package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification
import spock.lang.Unroll

class ExternalTranscribeControllerSpec extends Specification implements ControllerUnitTest<TranscribeController>, DataTest {

    Task task
    ExternalEditorService editor
    ExternalTranscriptionService transcriptionService
    AuditService audit

    void setup() {
        mockDomains(Task, Project, Template, ViewedTask, Transcription, User, Field)
        def template = new Template(name: 'External', viewName: 'externalTranscribe',
                viewParams: [externalProvider: 'demo']).save(validate: false)
        def project = new Project(name: 'Project', template: template, archived: false).save(validate: false)
        task = new Task(project: project, externalIdentifier: 'external-task').save(validate: false)
        controller.userService = Stub(UserService) {
            getCurrentUserId() >> '42'
            getCurrentUser() >> new User(userId: '42')
        }
        audit = Stub(AuditService) {
            hasCurrentTranscriptionView(_, '42') >> true
            isTaskLockedForTranscription(_, '42') >> false
        }
        controller.auditService = audit
        editor = Mock(ExternalEditorService)
        editor.isExternal(_) >> true
        controller.externalEditorService = editor
        transcriptionService = Mock(ExternalTranscriptionService)
        controller.externalTranscriptionService = transcriptionService
        params.id = task.id
        request.method = 'POST'
    }

    void 'launch uses server derived task and user identifiers'() {
        when:
        controller.launchExternalEditor()

        then:
        1 * editor.launch('demo', 'external-task', '42') >> 'https://editor.example/embed/token'
        response.json.editorUrl == 'https://editor.example/embed/token'
        response.getHeader('Cache-Control') == 'no-store'
        response.getHeader('Referrer-Policy') == 'no-referrer'
    }

    void 'launch requires a current assignment'() {
        given:
        controller.auditService = Stub(AuditService) {
            hasCurrentTranscriptionView(_, '42') >> false
        }

        when:
        controller.launchExternalEditor()

        then:
        0 * editor.launch(_, _, _)
        response.status == 403
    }

    void 'launch does not reopen a completed transcription'() {
        given:
        task.addToTranscriptions(new Transcription(task: task, project: task.project, fullyTranscribedBy: '42'))

        when:
        controller.launchExternalEditor()

        then:
        0 * editor.launch(_, _, _)
        response.status == 403
    }

    @Unroll
    void 'incomplete or unavailable progress never records a contribution: #scenario'() {
        when:
        controller.save()

        then:
        1 * editor.complete('demo', 'external-task', '42') >> {
            if (scenario == 'unavailable') throw new ExternalEditorException('unavailable')
            false
        }
        0 * transcriptionService.complete(*_)
        response.redirectedUrl.contains('/transcribe/task/')
        flash.message

        where:
        scenario << ['incomplete', 'unavailable']
    }

    void 'completed progress uses the transactional completion service'() {
        when:
        controller.save()

        then:
        1 * editor.complete('demo', 'external-task', '42') >> true
        1 * transcriptionService.complete(task.id, 'external-task', 'demo', '42', _, _, _) >> 'already-complete'
        response.redirectedUrl.contains('/transcribe/showNextAction/')
    }
}
