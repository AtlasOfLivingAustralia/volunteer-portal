package au.org.ala.volunteer

import grails.gorm.transactions.Transactional

@Transactional
class ProjectStagingService {

    /**
     * Searches for an existing ProjectStagingProfile for the given project. If none exists, one is created.
     * @param project The project tasks are being added to
     * @return the ProjectStagingProfile
     */
    def findProjectStagingProfile(Project project) {
        def profile = ProjectStagingProfile.findByProject(project)
        if (!profile) {
            profile = new ProjectStagingProfile(project: project)
            profile.save(flush: true, failOnError: true)
        }

        if (!profile.fieldDefinitions.find { it.fieldName == 'externalIdentifier'}) {
            profile.addToFieldDefinitions(new StagingFieldDefinition(fieldDefinitionType: FieldDefinitionType.NameRegex,
                    format: "^(.*)\$", fieldName: "externalIdentifier"))
        }
        profile
    }

    /**
     * Clones the project staging profile of a source project to a new project.
     * @param sourceProject the source project to copy from
     * @param newProject the destination project
     */
    def cloneProjectStagingProfile(Project sourceProject, Project newProject) {
        def sourceProjectProfile = findProjectStagingProfile(sourceProject)

        // Clone to new project
        def newProfile = new ProjectStagingProfile(project: newProject)
        newProfile.save(flush: true, failOnError: true)

        for (StagingFieldDefinition fieldDefinition : sourceProjectProfile.fieldDefinitions) {
            def newFieldDef = new StagingFieldDefinition(fieldDefinitionType: fieldDefinition.fieldDefinitionType,
                fieldName: fieldDefinition.fieldName,
                format: fieldDefinition.format,
                profile: newProfile,
                recordIndex: fieldDefinition.recordIndex
            )
            newFieldDef.save(flush: true, failOnError: true)
            newProfile.addToFieldDefinitions(newFieldDef)
        }
    }
}
