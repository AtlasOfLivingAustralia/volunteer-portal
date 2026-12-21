package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification

class ExternalTaskControllerSpec extends Specification implements ControllerUnitTest<TaskController>, DataTest {

    Project project

    void setup() {
        mockDomains(Task, Project, Template, Transcription, Field, ViewedTask)
        Project.metaClass.'static'.lock = { Serializable id -> Project.get(id) }
        def template = new Template(name: 'External', viewName: 'externalTranscribe').save(validate: false, flush: true)
        project = new Project(name: 'Project', template: template, archived: false).save(validate: false, flush: true)
        controller.projectService = Stub(ProjectService) {
            isAdminForProject(_) >> true
        }
        params.projectId = project.id
        params.externalIdentifier = 'external-task'
        request.method = 'POST'
    }

    void 'creates an external task without multimedia'() {
        when:
        controller.createExternalTask()

        then:
        Task.count() == 1
        Task.findByExternalIdentifierAndProject('external-task', project)
        !Task.findByExternalIdentifierAndProject('external-task', project).multimedia
        Transcription.count() == 1
        flash.message == 'External task created.'
    }

    void 'rejects duplicate external identifiers'() {
        given:
        new Task(project: project, externalIdentifier: 'external-task').save(validate: false, flush: true)

        when:
        controller.createExternalTask()

        then:
        Task.count() == 1
        flash.message.contains('already exists')
    }

    void 'requires expedition administration permission'() {
        given:
        controller.projectService = Stub(ProjectService) {
            isAdminForProject(_) >> false
        }

        when:
        controller.createExternalTask()

        then:
        Task.count() == 0
        view == '/notPermitted'
    }
}
