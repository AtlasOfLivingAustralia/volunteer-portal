package au.org.ala.volunteer

import com.google.common.hash.Hashing
import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import org.springframework.mock.web.MockMultipartFile
import spock.lang.Specification

import java.nio.file.Files

class ResumableUploadControllerSpec extends Specification implements ControllerUnitTest<AjaxController>, DataTest {

    File directory

    def setup() {
        mockDomain(Project)
        directory = Files.createTempDirectory('resumable-controller-spec').toFile()
        controller.projectService = Stub(ProjectService) {
            isAdminForProject(_) >> true
        }
    }

    def cleanup() {
        directory.deleteDir()
    }

    void "rejects a disguised #type after its last chunk"() {
        given:
        def project = new Project(name: 'Test').save(validate: false)
        byte[] content = '<html>payload</html>'.bytes
        String hash = Hashing.md5().hashBytes(content).toString()
        def cmd = new ResumableUploadCommand(
                projectId: project.id, resumableFilename: [filename] as Set,
                resumableIdentifier: ['upload-1'] as Set, resumableRelativePath: [filename] as Set,
                resumableType: [mimeType] as Set, resumableChunkNumber: 1, resumableTotalChunks: 1,
                resumableChunkSize: content.length, resumableCurrentChunkSize: content.length,
                resumableTotalSize: content.length, checksum: [hash] as Set, completeChecksum: [hash] as Set)
        cmd.stagingService = Stub(StagingService) {
            createUploadChunksPath(_, _) >> new File(directory, 'chunks').path
            createStagedPath(_, _) >> new File(directory, filename).path
        }
        request.method = 'POST'
        request.addFile(new MockMultipartFile('file', filename, mimeType, content))

        when:
        controller."${action}"(cmd)

        then:
        response.status == 400
        response.text == expected
        !new File(directory, filename).exists()

        where:
        type    | action                 | filename    | mimeType     | expected
        'image' | 'resumableUploadImage' | 'image.png' | 'image/png'  | UploadValidation.INVALID_STAGED_IMAGE
        'audio' | 'resumableUploadAudio' | 'audio.mp3' | 'audio/mpeg' | UploadValidation.INVALID_AUDIO
    }
}
