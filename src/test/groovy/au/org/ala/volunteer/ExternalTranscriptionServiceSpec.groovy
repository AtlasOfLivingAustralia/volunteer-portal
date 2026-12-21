package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import spock.lang.Specification

class ExternalTranscriptionServiceSpec extends Specification implements ServiceUnitTest<ExternalTranscriptionService>, DataTest {

    Task task
    FieldSyncService fieldSync

    void setup() {
        mockDomains(Task, Project, Template, ViewedTask, Transcription, User, Field)
        Task.metaClass.'static'.lock = { Serializable id -> Task.get(id) }
        def template = new Template(name: 'External', viewName: 'externalTranscribe',
                viewParams: [externalProvider: 'demo']).save(validate: false, flush: true)
        def project = new Project(name: 'Project', template: template, archived: false).save(validate: false, flush: true)
        task = new Task(project: project, externalIdentifier: 'external-task').save(validate: false, flush: true)
        service.auditService = Stub(AuditService) {
            hasCurrentTranscriptionView(_, '42') >> true
            isTaskLockedForTranscription(_, '42') >> false
        }
        service.userService = Stub(UserService)
        fieldSync = Mock(FieldSyncService)
        service.fieldSyncService = fieldSync
    }

    void 'provider or task changes prevent completion'() {
        when:
        String result = service.complete(task.id, 'different-id', 'demo', '42', [:], 10, '127.0.0.1')

        then:
        result == 'This task is no longer available for submission.'
        0 * fieldSync.syncFields(*_)
    }

    void 'provider changes after the progress request prevent completion'() {
        given:
        task.project.template.viewParams = [externalProvider: 'other']
        task.project.template.save(validate: false, flush: true)

        when:
        String result = service.complete(task.id, 'external-task', 'demo', '42', [:], 10, '127.0.0.1')

        then:
        result == 'This task is no longer available for submission.'
        0 * fieldSync.syncFields(*_)
    }

    void 'a repeated submission does not record another contribution'() {
        given:
        new Transcription(task: task, project: task.project, fullyTranscribedBy: '42').save(validate: false)

        when:
        String result = service.complete(task.id, 'external-task', 'demo', '42', [:], 10, '127.0.0.1')

        then:
        result == 'already-complete'
        0 * fieldSync.syncFields(*_)
    }

    void 'a valid first submission uses the normal field synchronisation'() {
        when:
        String result = service.complete(task.id, 'external-task', 'demo', '42', [:], 10, '127.0.0.1')

        then:
        1 * fieldSync.truncateFieldsForProject(_) >> []
        1 * fieldSync.syncFields(_, [:], '42', true, false, null, [], '127.0.0.1', _ as Transcription)
        result == null
    }
}
