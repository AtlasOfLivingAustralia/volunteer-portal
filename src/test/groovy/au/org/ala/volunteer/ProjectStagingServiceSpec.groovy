package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import spock.lang.Specification

class ProjectStagingServiceSpec extends Specification implements ServiceUnitTest<ProjectStagingService>, DataTest {

    def setupSpec() {
        mockDomains(Project, ProjectStagingProfile, StagingFieldDefinition)
    }

    def "finds or creates a task staging profile with a single external identifier"() {
        given:
        def project = new Project(name: 'Test', template: new Template(), institution: new Institution(),
                projectType: new ProjectType()).save(validate: false)

        when:
        def profile = service.findProjectStagingProfile(project)
        profile.save(flush: true, failOnError: true)
        def found = service.findProjectStagingProfile(project)

        then:
        found.id == profile.id
        found.fieldDefinitions.size() == 1
        found.fieldDefinitions.first().fieldName == 'externalIdentifier'
        found.fieldDefinitions.first().fieldDefinitionType == FieldDefinitionType.NameRegex
        found.fieldDefinitions.first().format == '^(.*)$'
    }

    def "clones task staging field definitions to the destination project"() {
        given:
        def source = new Project(name: 'Source', template: new Template(), institution: new Institution(),
                projectType: new ProjectType()).save(validate: false)
        def destination = new Project(name: 'Destination', template: new Template(), institution: new Institution(),
                projectType: new ProjectType()).save(validate: false)
        def sourceProfile = service.findProjectStagingProfile(source)
        sourceProfile.addToFieldDefinitions(new StagingFieldDefinition(fieldName: 'specimen',
                fieldDefinitionType: FieldDefinitionType.NameRegex, format: '(.*)', recordIndex: 2))
        sourceProfile.save(flush: true, failOnError: true)

        when:
        service.cloneProjectStagingProfile(source, destination)
        def copied = ProjectStagingProfile.findByProject(destination)

        then:
        copied != null
        copied.id != sourceProfile.id
        copied.fieldDefinitions*.fieldName as Set == ['externalIdentifier', 'specimen'] as Set
        def field = copied.fieldDefinitions.find { it.fieldName == 'specimen' }
        field.fieldDefinitionType == FieldDefinitionType.NameRegex
        field.format == '(.*)'
        field.recordIndex == 2
        field.profile.id == copied.id
    }
}
