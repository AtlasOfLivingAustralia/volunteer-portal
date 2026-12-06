package au.org.ala.volunteer

import com.google.common.hash.Hashing
import org.springframework.mock.web.MockMultipartFile
import spock.lang.Specification

import java.nio.file.Files

class FileUploadServiceSpec extends Specification {

    def "uploadFile stores files with hash-based names for the default overload"() {
        given:
        def service = new FileUploadService()
        def directory = Files.createTempDirectory('upload-service-spec').toFile()
        def bytes = 'image-bytes'.bytes
        def upload = new MockMultipartFile('heroImage', '../../hero.png', 'image/png', bytes)

        when:
        def uploaded = service.uploadFile(directory, upload)

        then:
        uploaded.name == "${Hashing.sha256().hashBytes(bytes)}.png"
        uploaded.exists()

        cleanup:
        uploaded?.delete()
        directory?.deleteDir()
    }

    def "extension derives from content type and does not trust original filenames"() {
        given:
        def service = new FileUploadService()

        expect:
        service.extension(new MockMultipartFile('f', 'payload.exe', 'application/octet-stream', 'x'.bytes)) == 'bin'
        service.extension(new MockMultipartFile('f', 'sound.tmp', 'audio/x-m4a', 'x'.bytes)) == 'm4a'
    }
}
