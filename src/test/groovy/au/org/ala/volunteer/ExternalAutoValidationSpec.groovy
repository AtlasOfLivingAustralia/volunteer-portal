package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import spock.lang.Specification

class ExternalAutoValidationSpec extends Specification implements ServiceUnitTest<ValidationService>, DataTest {

    void 'external tasks are not automatically validated'() {
        given:
        mockDomains(Task, Project, Template, Transcription)
        def template = new Template(name: 'External', viewName: 'externalTranscribe').save(validate: false)
        def project = new Project(name: 'Project', template: template).save(validate: false)
        def task = new Task(project: project, externalIdentifier: 'external-task').save(validate: false)
        service.projectService = Mock(ProjectService)

        when:
        service.autoValidate([task.id] as Set<Long>)

        then:
        0 * service.projectService.doesTemplateSupportMultiTranscriptions(_)
        !task.fullyValidatedBy
    }
}
