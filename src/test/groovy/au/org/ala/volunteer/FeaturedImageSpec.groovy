package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import grails.web.mapping.LinkGenerator
import com.drew.imaging.ImageMetadataReader
import com.drew.metadata.file.FileTypeDirectory
import org.grails.spring.beans.factory.InstanceFactoryBean
import org.jooq.DSLContext
import spock.lang.Specification

import javax.imageio.ImageIO
import java.awt.image.BufferedImage
import java.nio.file.Files

class FeaturedImageSpec extends Specification implements ServiceUnitTest<ProjectService>, DataTest {

    static class ProjectWithFailingSave extends Project {
        Project save(Map options) {
            throw new IllegalStateException('database failure')
        }
    }

    File imagesHome
    Project project
    Closure<DSLContext> jooqContextFactoryBean = { -> null }

    def setup() {
        defineBeans {
            jooqContextFactory(InstanceFactoryBean, jooqContextFactoryBean, Closure)
        }
        mockDomain(Project)
        imagesHome = Files.createTempDirectory('featured-image-spec').toFile()
        grailsApplication.config.images.home = imagesHome.absolutePath
        grailsApplication.config.images.urlPrefix = 'images/'
        grailsApplication.config.server.url = 'https://example.org'
        service.grailsLinkGenerator = Stub(LinkGenerator) {
            resource(_) >> '/banners/default-expedition-large.jpg'
        }
        project = new Project(name: 'Test expedition', template: new Template(),
                institution: new Institution(), projectType: new ProjectType())
        project.id = 42
    }

    def cleanup() {
        imagesHome?.deleteDir()
    }

    private byte[] imageBytes(String format, int width) {
        def image = new BufferedImage(width, 100, format == 'png' ? BufferedImage.TYPE_INT_ARGB : BufferedImage.TYPE_INT_RGB)
        def output = new ByteArrayOutputStream()
        assert ImageIO.write(image, format, output)
        output.toByteArray()
    }

    def "stores and locates #format images at width #width"() {
        when:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes(format, width)))

        then:
        def file = new File(imagesHome, "project/42/expedition-image.${format}")
        file.exists()
        ImageIO.read(file).width == Math.min(width, 600)
        ImageIO.read(file).colorModel.hasAlpha() == (format == 'png')
        format != 'png' || (ImageIO.read(file).getRGB(0, 0) >>> 24) == 0
        ImageMetadataReader.readMetadata(file).getFirstDirectoryOfType(FileTypeDirectory)
                .getString(FileTypeDirectory.TAG_EXPECTED_FILE_NAME_EXTENSION) == format
        service.hasFeaturedImage(project)
        service.getFeaturedImage(project) == "https://example.org/images/project/42/expedition-image.${format}"
        service.getFeaturedImageMetadata(project) != null

        where:
        format | width
        'jpg'  | 400
        'jpg'  | 800
        'png'  | 400
        'png'  | 800
    }

    def "replacing images removes the old extension and deletion removes both"() {
        given:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes(first, 400)))

        when:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes(second, 400)))

        then:
        !new File(imagesHome, "project/42/expedition-image.${first}").exists()
        service.getFeaturedImage(project).endsWith("expedition-image.${second}")

        when:
        new File(imagesHome, "project/42/expedition-image.${first}").bytes = imageBytes(first, 400)
        service.deleteFeaturedImage(project)

        then:
        !service.hasFeaturedImage(project)
        service.getFeaturedImageMetadata(project) == null
        service.getFeaturedImage(project) == '/banners/default-expedition-large.jpg'

        where:
        first | second
        'jpg' | 'png'
        'png' | 'jpg'
    }

    def "invalid upload preserves the existing image"() {
        given:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes('jpg', 400)))

        when:
        service.setFeaturedImage(project, new ByteArrayInputStream('not an image'.bytes))

        then:
        thrown(IllegalArgumentException)
        service.hasFeaturedImage(project)
        service.getFeaturedImage(project).endsWith('expedition-image.jpg')
        new File(imagesHome, 'project/42').list().toList() == ['expedition-image.jpg']
    }

    def "cleanup failure reports that a same-extension replacement was published"() {
        given:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes('jpg', 400)))
        def alternate = new File(imagesHome, 'project/42/expedition-image.png')
        alternate.mkdirs()
        new File(alternate, 'block-deletion').text = 'present'

        when:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes('jpg', 500)))

        then:
        def error = thrown(FeaturedImagePublishedException)
        error.message.contains('was published')
        error.cause instanceof IOException
        ImageIO.read(new File(imagesHome, 'project/42/expedition-image.jpg')).width == 500
        alternate.exists()
    }

    def "timestamp failure reports that the replacement was published"() {
        given:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes('jpg', 400)))
        def failingProject = new ProjectWithFailingSave(id: 42)

        when:
        service.setFeaturedImage(failingProject, new ByteArrayInputStream(imageBytes('jpg', 500)))

        then:
        def error = thrown(FeaturedImagePublishedException)
        error.message.contains('was published')
        error.cause.message == 'database failure'
        ImageIO.read(new File(imagesHome, 'project/42/expedition-image.jpg')).width == 500
    }

    def "legacy PNG stored as jpg remains accessible and is replaced correctly"() {
        given:
        def legacy = new File(imagesHome, 'project/42/expedition-image.jpg')
        legacy.parentFile.mkdirs()
        legacy.bytes = imageBytes('png', 400)

        expect:
        service.hasFeaturedImage(project)
        service.getFeaturedImage(project).endsWith('expedition-image.jpg')
        service.getFeaturedImageMetadata(project) != null

        when:
        legacy.withInputStream { service.setFeaturedImage(project, it) }

        then:
        !legacy.exists()
        service.getFeaturedImage(project).endsWith('expedition-image.png')
    }

    def "cloning copies the featured image with its extension without a background image"() {
        given:
        service.setFeaturedImage(project, new ByteArrayInputStream(imageBytes(format, 400)))
        def destination = new Project()
        destination.id = 43

        when:
        service.copyExpeditionImages(project, destination)

        then:
        service.getFeaturedImage(destination).endsWith("project/43/expedition-image.${format}")
        ImageIO.read(new File(imagesHome, "project/43/expedition-image.${format}")) != null

        where:
        format << ['jpg', 'png']
    }

    def "cloning preserves image attribution and background overlay settings"() {
        given:
        project.name = 'Original'
        project.template = new Template()
        project.institution = new Institution()
        project.projectType = new ProjectType()
        project.featuredImageCopyright = featuredAttribution
        project.backgroundImageAttribution = backgroundAttribution
        project.backgroundImageOverlayColour = overlay
        project.save(validate: false)
        File directory = new File(imagesHome, "project/${project.id}")
        directory.mkdirs()
        byte[] featured = imageBytes('jpg', 400)
        byte[] background = imageBytes('png', 400)
        new File(directory, 'expedition-image.jpg').bytes = featured
        new File(directory, 'expedition-background-image.png').bytes = background
        service.userService = Stub(UserService) {
            getCurrentUser() >> null
        }
        def staging = Mock(ProjectStagingService)
        service.projectStagingService = staging

        when:
        Project clone = service.cloneProject(project, 'Copy')

        then:
        1 * staging.cloneProjectStagingProfile(project, _ as Project)
        clone.id != project.id
        Project.get(clone.id).featuredImageCopyright == featuredAttribution
        Project.get(clone.id).backgroundImageAttribution == backgroundAttribution
        Project.get(clone.id).backgroundImageOverlayColour == overlay
        new File(imagesHome, "project/${clone.id}/expedition-image.jpg").bytes == featured
        new File(imagesHome, "project/${clone.id}/expedition-background-image.png").bytes == background

        where:
        featuredAttribution | backgroundAttribution | overlay
        'Banner credit'     | 'Background credit'   | 'rgba(0, 0, 0, 0.5)'
        null                | null                  | null
        ''                  | ''                    | ''
    }

}
