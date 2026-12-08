package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import grails.web.mapping.LinkGenerator
import com.drew.imaging.ImageMetadataReader
import com.drew.metadata.file.FileTypeDirectory
import org.grails.spring.beans.factory.InstanceFactoryBean
import org.jooq.DSLContext
import org.springframework.mock.web.MockMultipartFile
import spock.lang.Specification

import javax.imageio.ImageIO
import java.awt.image.BufferedImage
import java.nio.file.Files

class FeaturedImageSpec extends Specification implements ServiceUnitTest<ProjectService>, DataTest {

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
        project = new Project()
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

    def "staged images retain their extension and replace each other"() {
        given:
        def staging = new ProjectStagingService(grailsApplication: grailsApplication)
        def descriptor = new NewProjectDescriptor(stagingId: 'staged')

        when:
        staging.uploadProjectImage(descriptor, new MockMultipartFile('image', 'image.jpg', 'image/jpeg', imageBytes('jpg', 400)))
        staging.uploadProjectImage(descriptor, new MockMultipartFile('image', 'image.png', 'image/png', imageBytes('png', 400)))

        then:
        staging.hasProjectImage(descriptor)
        staging.getProjectImageUrl(descriptor).endsWith('projectStaging/staged/expedition-image.png')
        !new File(imagesHome, 'projectStaging/staged/expedition-image.jpg').exists()

        when:
        staging.clearProjectImage(descriptor)

        then:
        !staging.hasProjectImage(descriptor)
    }
}
