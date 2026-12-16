package au.org.ala.volunteer

import au.com.bytecode.opencsv.CSVReader
import org.apache.commons.io.FilenameUtils
import org.apache.pdfbox.io.MemoryUsageSetting
import org.apache.pdfbox.pdmodel.PDDocument
import org.apache.tika.Tika
import org.springframework.web.multipart.MultipartFile

import javax.imageio.ImageIO
import javax.imageio.stream.MemoryCacheImageInputStream
import java.nio.charset.CodingErrorAction
import java.nio.charset.StandardCharsets

class UploadValidation {

    static final String INVALID_IMAGE = 'Upload failed: please choose a valid JPEG or PNG image. Renaming a file does not change its format.'
    static final String INVALID_CSV = 'Upload failed: please choose a valid UTF-8 CSV file. Renaming a file does not change its format.'
    static final String INVALID_STAGED_IMAGE = 'Upload failed: please choose a valid JPEG, PNG or GIF image, or a valid text shadow file.'
    static final String INVALID_AUDIO = 'Upload failed: please choose a valid AAC, WAV, MP3, M4A or OGG audio file.'
    static final String INVALID_PDF = 'Upload failed: please choose a valid PDF file.'
    private static final Map<String, String> IMAGE_FORMATS = ['image/jpeg': 'jpeg', 'image/png': 'png', 'image/gif': 'gif']
    private static final List<String> CSV_TYPES = ['text/plain', 'text/csv', 'application/octet-stream', 'application/vnd.ms-excel']

    static boolean image(MultipartFile file) {
        file && !file.empty && image(file.inputStream, file.contentType, ['image/jpeg', 'image/png'])
    }

    static boolean image(InputStream input, String contentType, List<String> allowedTypes) {
        String format = IMAGE_FORMATS[contentType]
        if (!format || !allowedTypes.contains(contentType)) {
            input.close()
            return false
        }
        try {
            return input.withCloseable {
                new MemoryCacheImageInputStream(it).withCloseable { imageInput ->
                    def readers = ImageIO.getImageReaders(imageInput)
                    if (!readers.hasNext()) return false
                    def reader = readers.next()
                    try {
                        if (!reader.formatName.equalsIgnoreCase(format)) return false
                        reader.input = imageInput
                        return reader.read(0) != null
                    } finally {
                        reader.dispose()
                    }
                }
            }
        } catch (IOException ignored) {
            return false
        }
    }

    static boolean csv(MultipartFile file) {
        if (!file || file.empty || !CSV_TYPES.contains(file.contentType)) return false
        try {
            if (!file.inputStream.withCloseable { validText(it) }) return false
            return file.inputStream.withCloseable { input ->
                def csvReader = new CSVReader(new InputStreamReader(input, StandardCharsets.UTF_8))
                while (csvReader.readNext() != null) { }
                true
            }
        } catch (IOException ignored) {
            return false
        }
    }

    static boolean text(InputStream input) {
        try {
            return input.withCloseable { validText(it) }
        } catch (IOException ignored) {
            return false
        }
    }

    static boolean stagedImage(File file, String filename, String contentType) {
        String extension = FilenameUtils.getExtension(filename).toLowerCase(Locale.ROOT)
        if (contentType == 'text/plain') {
            return extension == 'txt' && text(file.newInputStream())
        }
        def extensions = ['image/jpeg': ['jpg', 'jpeg'], 'image/png': ['png'], 'image/gif': ['gif']]
        return extensions[contentType]?.contains(extension) &&
                image(file.newInputStream(), contentType, ['image/jpeg', 'image/png', 'image/gif'])
    }

    static boolean audio(MultipartFile file) {
        file && !file.empty && audio(file.inputStream, file.contentType)
    }

    static boolean audio(InputStream input, String contentType) {
        def formats = [
                'audio/aac': ['audio/aac', 'audio/x-aac'],
                'audio/vnd.dlna.adts': ['audio/aac', 'audio/x-aac'],
                'audio/wav': ['audio/wav', 'audio/x-wav', 'audio/vnd.wave'],
                'audio/mpeg': ['audio/mpeg'],
                'audio/x-m4a': ['audio/mp4', 'audio/x-m4a'],
                'audio/ogg': ['audio/ogg', 'application/ogg']
        ]
        if (!formats.containsKey(contentType)) {
            input.close()
            return false
        }
        try {
            return input.withCloseable { formats[contentType].contains(new Tika().detect(it)) }
        } catch (IOException ignored) {
            return false
        }
    }

    static boolean stagedAudio(File file, String filename, String contentType) {
        def extensions = [
                'audio/aac': ['aac'], 'audio/vnd.dlna.adts': ['aac'],
                'audio/wav': ['wav'], 'audio/mpeg': ['mp3'],
                'audio/x-m4a': ['m4a'], 'audio/ogg': ['ogg']
        ]
        String extension = FilenameUtils.getExtension(filename).toLowerCase(Locale.ROOT)
        return extensions[contentType]?.contains(extension) && audio(file.newInputStream(), contentType)
    }

    static boolean pdf(MultipartFile file) {
        if (!file || file.empty || file.contentType != 'application/pdf') return false
        try {
            return new BufferedInputStream(file.inputStream).withCloseable { input ->
                input.mark(5)
                byte[] header = input.readNBytes(5)
                if (new String(header, StandardCharsets.US_ASCII) != '%PDF-') {
                    return false
                }
                input.reset()
                PDDocument.load(input, MemoryUsageSetting.setupTempFileOnly()).withCloseable { document ->
                    document.numberOfPages > 0
                }
            }
        } catch (IOException ignored) {
            return false
        }
    }

    private static boolean validText(InputStream input) {
        def decoder = StandardCharsets.UTF_8.newDecoder()
                .onMalformedInput(CodingErrorAction.REPORT)
                .onUnmappableCharacter(CodingErrorAction.REPORT)
        def reader = new BufferedReader(new InputStreamReader(input, decoder))
        char[] buffer = new char[8192]
        def prefix = new StringBuilder()
        boolean hasContent = false
        boolean hasCharacters = false
        int count
        while ((count = reader.read(buffer)) != -1) {
            hasCharacters = true
            for (int i = 0; i < count; i++) {
                char c = buffer[i]
                if (Character.isISOControl(c) && !((int) c in [9, 10, 13])) return false
                if (!hasContent && (Character.isWhitespace(c) || c == ('\uFEFF' as char))) continue
                hasContent = true
                if (prefix.length() < 2048) prefix.append(c)
            }
        }
        return hasCharacters && !(prefix.toString().toLowerCase(Locale.ROOT) ==~ /(?s)^<\s*(?:![a-z-]|\?[a-z]|\/?[a-z][a-z0-9:-]*(?:\s|\/?>)).*/)
    }
}
