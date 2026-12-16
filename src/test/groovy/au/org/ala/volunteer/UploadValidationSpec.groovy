package au.org.ala.volunteer

import org.apache.pdfbox.pdmodel.PDDocument
import org.apache.pdfbox.pdmodel.PDPage
import org.springframework.mock.web.MockMultipartFile
import spock.lang.Specification

import javax.imageio.ImageIO
import javax.sound.sampled.AudioFileFormat
import javax.sound.sampled.AudioFormat
import javax.sound.sampled.AudioInputStream
import javax.sound.sampled.AudioSystem
import java.awt.image.BufferedImage

class UploadValidationSpec extends Specification {

    void "valid images are decoded and must match the declared format"() {
        expect:
        UploadValidation.image(upload('image.png', type, bytes)) == valid

        where:
        type         | bytes                          | valid
        'image/png'  | imageBytes('png')              | true
        'image/jpeg' | imageBytes('jpg')              | true
        'image/png'  | '<html>payload</html>'.bytes   | false
        'image/png'  | imageBytes('jpg')              | false
        'image/gif'  | imageBytes('gif')              | false
        'image/png'  | Arrays.copyOf(imageBytes('png'), 30) | false
    }

    void "CSV validation accepts UTF-8 data and rejects non-text and HTML documents"() {
        expect:
        UploadValidation.csv(upload('data.csv', type, bytes)) == valid

        where:
        type                       | bytes                                           | valid
        'text/csv'                 | 'name,value\nA,one\n'.bytes                     | true
        'application/vnd.ms-excel' | '\uFEFFname,value\n"Café","two, three"\n'.getBytes('UTF-8') | true
        'application/octet-stream' | 'single-column\n'.bytes                         | true
        'text/csv'                 | '<!DOCTYPE html><html>payload</html>'.bytes     | false
        'text/csv'                 | '<img src=x onerror=alert(1)>'.bytes             | false
        'text/csv'                 | ((' ' * 5000) + '<html>payload</html>').bytes   | false
        'text/csv'                 | [0xff, 0xfe, 0x00, 0x01] as byte[]             | false
        'text/csv'                 | 'name,\u0000value'.bytes                        | false
        'image/png'                | 'name,value'.bytes                              | false
    }

    void "PDF uploads must contain a readable document"() {
        given:
        def output = new ByteArrayOutputStream()
        new PDDocument().withCloseable { document ->
            document.addPage(new PDPage())
            document.save(output)
        }

        expect:
        UploadValidation.pdf(upload('tutorial.pdf', 'application/pdf', output.toByteArray()))
        !UploadValidation.pdf(upload('tutorial.pdf', 'application/pdf', '<html>payload</html>'.bytes))
        !UploadValidation.pdf(upload('tutorial.pdf', 'application/pdf', '%PDF-1.7\ninvalid'.bytes))
        !UploadValidation.pdf(upload('tutorial.pdf', 'text/plain', output.toByteArray()))
    }

    void "audio type is detected from the content"() {
        given:
        def wav = new ByteArrayOutputStream()
        def format = new AudioFormat(8000, 16, 1, true, false)
        new AudioInputStream(new ByteArrayInputStream(new byte[160]), format, 80).withCloseable {
            AudioSystem.write(it, AudioFileFormat.Type.WAVE, wav)
        }

        expect:
        UploadValidation.audio(upload('sample.wav', 'audio/wav', wav.toByteArray()))
        !UploadValidation.audio(upload('sample.mp3', 'audio/mpeg', wav.toByteArray()))
        !UploadValidation.audio(upload('sample.wav', 'audio/wav', '<html>payload</html>'.bytes))
    }

    void "accepts supported #type audio files"() {
        given:
        byte[] bytes = getClass().getResourceAsStream("/upload-validation/tone.${extension}").bytes

        expect:
        UploadValidation.audio(upload("tone.${extension}", type, bytes))

        where:
        extension | type
        'aac'     | 'audio/aac'
        'aac'     | 'audio/vnd.dlna.adts'
        'm4a'     | 'audio/x-m4a'
    }

    void "staged images and text must match their declared type and extension"() {
        given:
        File file = File.createTempFile('upload-validation-', '.tmp')
        file.bytes = bytes

        expect:
        UploadValidation.stagedImage(file, filename, type) == valid

        cleanup:
        file.delete()

        where:
        filename      | type         | bytes                        | valid
        'image.gif'   | 'image/gif'  | imageBytes('gif')            | true
        'image.png'   | 'image/png'  | imageBytes('png')            | true
        'image.html'  | 'image/png'  | imageBytes('png')            | false
        'image.png'   | 'image/png'  | '<html>payload</html>'.bytes | false
        'shadow.txt'  | 'text/plain' | 'a valid shadow'.bytes       | true
        'shadow.txt'  | 'text/plain' | '<html>payload</html>'.bytes | false
        'shadow.html' | 'text/plain' | 'a valid shadow'.bytes       | false
    }

    private static MockMultipartFile upload(String name, String contentType, byte[] bytes) {
        new MockMultipartFile('file', name, contentType, bytes)
    }

    private static byte[] imageBytes(String format) {
        def output = new ByteArrayOutputStream()
        assert ImageIO.write(new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB), format, output)
        output.toByteArray()
    }
}
