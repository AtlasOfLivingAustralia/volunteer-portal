package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification
import spock.lang.Unroll

class ExternalValidateControllerSpec extends Specification implements ControllerUnitTest<ValidateController>, DataTest {

    Task task
    FieldSyncService fieldSync

    void setup() {
        mockDomains(Task, Project, Template, ViewedTask, Transcription)
        def template = new Template(name: 'External', viewName: 'externalTranscribe').save(validate: false)
        def project = new Project(name: 'Project', template: template, archived: false).save(validate: false)
        task = new Task(project: project, externalIdentifier: 'external-task').save(validate: false)
        controller.userService = Stub(UserService) {
            getCurrentUserId() >> '42'
            isValidator(_) >> true
        }
        fieldSync = Mock(FieldSyncService)
        controller.fieldSyncService = fieldSync
        params.id = task.id
        request.method = 'POST'
    }

    @Unroll
    void 'external tasks cannot be validated through #action'() {
        when:
        controller."${action}"()

        then:
        0 * fieldSync.syncFields(*_)
        response.redirectedUrl.contains('/task/showDetails/')
        flash.message.contains('not available')

        where:
        action << ['task', 'validate', 'saveProgress']
    }

    void 'background validation rejects external tasks'() {
        when:
        controller.backgroundSave()

        then:
        0 * fieldSync.syncFields(*_)
        !response.json.success
        response.json.status == 403
    }
}
