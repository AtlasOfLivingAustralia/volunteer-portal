package au.org.ala.volunteer

import grails.gorm.transactions.Transactional
import org.apache.commons.io.FileUtils
import org.springframework.web.multipart.MultipartFile

import java.nio.file.Files

@Transactional
class ProjectStagingService {

    def grailsApplication
    def projectService
    def institutionService
    def forumService

    public Project createProject(NewProjectDescriptor projectDescriptor) {

        def project = new Project(name: projectDescriptor.name)

        project.featuredOwner = projectDescriptor.featuredOwner
        project.institution = projectDescriptor.featuredOwnerId ? institutionService.findByIdOrName(projectDescriptor.featuredOwnerId, projectDescriptor.featuredOwner) : null
        project.featuredLabel = projectDescriptor.name
        project.shortDescription = projectDescriptor.shortDescription
        project.description = projectDescriptor.longDescription
        project.template = Template.get(projectDescriptor.templateId)
        project.projectType = ProjectType.get(projectDescriptor.projectTypeId)
        project.showMap = projectDescriptor.showMap
        project.mapInitLatitude = projectDescriptor.mapInitLatitude
        project.mapInitLongitude = projectDescriptor.mapInitLongitude
        project.mapInitZoomLevel = projectDescriptor.mapInitZoomLevel
        project.featuredImageCopyright = projectDescriptor.imageCopyright
        project.backgroundImageAttribution = projectDescriptor.backgroundImageCopyright
        project.tutorialLinks = projectDescriptor.tutorialLinks
        project.extractImageExifData = projectDescriptor.extractImageExifData

        if (project.template.supportMultipleTranscriptions && project.projectType.supportsMultipleTranscriptions()) {
            project.thresholdMatchingTranscriptions = projectDescriptor.thresholdMatchingTranscriptions?: Project.DEFAULT_THRESHOLD_MATCHING_TRANSCRIPTIONS
            project.transcriptionsPerTask = projectDescriptor.transcriptionsPerTask?: Project.DEFAULT_TRANSCRIPTIONS_PER_TASK
        } else {
            project.thresholdMatchingTranscriptions = Project.DEFAULT_THRESHOLD_MATCHING_TRANSCRIPTIONS
            project.transcriptionsPerTask = Project.DEFAULT_TRANSCRIPTIONS_PER_TASK
        }

        project.inactive = true
        def user = User.findByUserId(Long.parseLong(projectDescriptor.createdBy?.toString()))
        project.createdBy = user

        if (projectDescriptor.labelIds) {
            Label.findAllByIdInList(projectDescriptor.labelIds).each { project.addToLabels(it) }
        }
        if (projectDescriptor.picklistId) {
            project.picklistInstitutionCode = projectDescriptor.picklistId
        }

        project.save(failOnError: true, flush: true)

        // Now we have a project id we can copy over the file system artifacts
        // 1. Expedition Image
        def imageFile = new File(getProjectImagePath(projectDescriptor))
        if (imageFile && imageFile.exists()) {
            imageFile.withInputStream {
                projectService.setFeaturedImage(project, it)
            }
        }
        // 2. Background Image
        def backgroundImageFile = new File(getProjectBackgroundImagePath(projectDescriptor))
        if (backgroundImageFile?.exists()) {
            backgroundImageFile.withInputStream {
                //project.setBackgroundImage(it, backgroundImageFile.name.endsWith('png') ? 'image/png' : 'image/jpg')
                projectService.setBackgroundImage(project, it, backgroundImageFile.name.endsWith('png') ? 'image/png' : 'image/jpg')
            }
        }

        // if we get here we can clean up the staging area...
        purgeProject(projectDescriptor)

        // sign the creator up for project forum topic notifications
        forumService.watchProject(user, project, true)

        return project
    }

    def purgeProject(NewProjectDescriptor project) {

        def folder = getStagingRootFile(project)
        if (folder && folder.exists()) {
            FileUtils.deleteQuietly(folder);
        }

    }

    def uploadProjectImage(NewProjectDescriptor project, MultipartFile file) {
        def folder = getStagingRootFile(project)
        def extension = file.contentType == 'image/png' ? 'png' : 'jpg'
        def destFile = new File(folder, "expedition-image.${extension}")
        file.transferTo(destFile)
        def otherFile = new File(folder, "expedition-image.${extension == 'png' ? 'jpg' : 'png'}")
        Files.deleteIfExists(otherFile.toPath())
    }

    def uploadProjectBackgroundImage(NewProjectDescriptor project, MultipartFile file) {
        def destFile = new File(getProjectBackgroundImagePath(project, file.contentType))
        file.transferTo(destFile)
    }

    def clearProjectImage(NewProjectDescriptor project) {
        ['jpg', 'png'].each { extension ->
            Files.deleteIfExists(new File(getStagingRootFile(project), "expedition-image.${extension}").toPath())
        }
    }

    def clearProjectBackgroundImage(NewProjectDescriptor project) {
        def imageFile = new File(getProjectBackgroundImagePath(project))
        FileUtils.deleteQuietly(imageFile)
    }

    def hasProjectImage(NewProjectDescriptor project) {
        def f = new File(getProjectImagePath(project))
        return f.exists()
    }

    def getProjectImageUrl(NewProjectDescriptor project) {
        return grailsApplication.config.getProperty('server.url', String) +
                '/' + grailsApplication.config.getProperty('images.urlPrefix', String) +
                "projectStaging/${project.stagingId}/${new File(getProjectImagePath(project)).name}"
    }

    def getProjectBackgroundImageUrl(NewProjectDescriptor project) {
        return grailsApplication.config.getProperty('server.url', String) +
                '/' + grailsApplication.config.getProperty('images.urlPrefix', String) +
                "projectStaging/${project.stagingId}/expedition-background-image.jpg"
    }

    private String getProjectImagePath(NewProjectDescriptor project) {
        def folder = getStagingRootFile(project)
        def png = new File(folder, 'expedition-image.png')
        return png.exists() ? png.absolutePath : new File(folder, 'expedition-image.jpg').absolutePath
    }

    private String getProjectBackgroundImagePath(NewProjectDescriptor project, String contentType) {
        def folder = getStagingRootFile(project)
        return folder.getAbsolutePath() + "/expedition-background-image.${contentType == 'image/png' ? 'png' : 'jpg'}"
    }

    private String getProjectBackgroundImagePath(NewProjectDescriptor project) {
        def folder = getStagingRootFile(project)
        def f = new File(folder, 'expedition-background-image.png')
        return f.exists() ? f.absolutePath : folder.absolutePath + File.separator + 'expedition-background-image.jpg'
    }

    public void saveTempProjectDescriptor(String id, Reader body) {
        new File(getStagingRootFile(new NewProjectDescriptor(stagingId: id)), "autosave.json").withWriter {
            it << body
        }
    }

    public String getTempProjectDescriptor(String id) {
        def f = new File(getStagingRootFile(new NewProjectDescriptor(stagingId: id)), "autosave.json")
        return f.exists() ? f.text : null
    }

    public boolean stagingDirectoryExists(String stagingId) {
        new File(getStagingRootPath(stagingId)).exists()
    }

    private File getStagingRootFile(NewProjectDescriptor project) {
        ensureStagingDirectoryExists(project.stagingId)
    }

    public File ensureStagingDirectoryExists(String stagingId) {
        def f = new File(getStagingRootPath(stagingId))
        if (!f.exists()) {
            f.mkdirs()
        }
        return f;
    }

    private String getStagingRootPath(String stagingId) {
        return "${grailsApplication.config.getProperty('images.home', String)}/projectStaging/${stagingId}"
    }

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
     * @param sourceProject The source project to copy from
     * @param newProject The destination project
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
