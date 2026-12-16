package au.org.ala.volunteer

import com.google.common.hash.Hashing
import spock.lang.Specification

import javax.imageio.ImageIO
import java.awt.image.BufferedImage
import java.nio.file.Files

class ResumableUploadValidationSpec extends Specification {

    File directory
    File staged
    ResumableUploadCommand command

    def setup() {
        directory = Files.createTempDirectory('resumable-upload-spec').toFile()
        staged = new File(directory, 'image.png')
        command = new ResumableUploadCommand(
                projectId: 1, resumableFilename: ['image.png'] as Set,
                resumableIdentifier: ['upload-1'] as Set, resumableTotalChunks: 2)
        command.stagingService = Stub(StagingService) {
            createUploadChunksPath(1, 'image.png') >> new File(directory, 'chunks').path
            createStagedPath(1, 'image.png') >> staged.path
        }
    }

    def cleanup() {
        directory.deleteDir()
    }

    void "validates the assembled file before replacing a staged image"() {
        given:
        byte[] previous = 'existing image'.bytes
        staged.bytes = previous
        byte[] bytes = valid ? imageBytes() : '<html>payload</html>'.bytes
        int midpoint = (int) (bytes.length / 2)
        byte[] first = Arrays.copyOfRange(bytes, 0, midpoint)
        byte[] second = Arrays.copyOfRange(bytes, midpoint, bytes.length)
        command.completeChecksum = [md5(bytes)] as Set
        Closure<Boolean> validate = { File file -> UploadValidation.stagedImage(file, 'image.png', 'image/png') }

        when:
        command.resumableChunkNumber = 1
        command.checksum = [md5(first)] as Set
        assert command.uploadAndCheckChunk(new ByteArrayInputStream(first), validate)

        then:
        staged.bytes == previous

        when:
        command.resumableChunkNumber = 2
        command.checksum = [md5(second)] as Set
        def result
        try {
            result = command.uploadAndCheckChunk(new ByteArrayInputStream(second), validate)
        } catch (ResumableUploadCommand.InvalidUploadException ex) {
            result = ex.message
        }

        then:
        result == (valid ? true : UploadValidation.INVALID_STAGED_IMAGE)
        staged.bytes == (valid ? bytes : previous)
        command.chunkDir.list().length == 0

        where:
        valid << [true, false]
    }

    void "checksum mismatch does not replace the staged file"() {
        given:
        staged.text = 'existing'
        byte[] bytes = imageBytes()
        command.resumableTotalChunks = 1
        command.resumableChunkNumber = 1
        command.checksum = [md5(bytes)] as Set
        command.completeChecksum = [md5('different'.bytes)] as Set

        when:
        command.uploadAndCheckChunk(new ByteArrayInputStream(bytes), { true })

        then:
        def ex = thrown(ResumableUploadCommand.InvalidUploadException)
        ex.message.contains('checksum')
        staged.text == 'existing'
    }

    private static String md5(byte[] bytes) {
        Hashing.md5().hashBytes(bytes).toString()
    }

    private static byte[] imageBytes() {
        def output = new ByteArrayOutputStream()
        ImageIO.write(new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB), 'png', output)
        output.toByteArray()
    }
}
