package au.org.ala.volunteer

import au.org.ala.volunteer.jooq.tables.records.MultimediaRecord
import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import org.jooq.DSLContext
import org.jooq.JSONB
import org.jooq.SQLDialect
import org.jooq.TransactionalCallable
import org.jooq.exception.DataAccessException
import org.jooq.impl.DSL
import org.jooq.tools.jdbc.MockConnection
import org.jooq.tools.jdbc.MockDataProvider
import org.jooq.tools.jdbc.MockResult
import org.springframework.context.support.StaticMessageSource
import software.amazon.awssdk.services.s3.model.S3Exception
import spock.lang.Specification
import spock.lang.TempDir
import spock.lang.Unroll

import java.sql.SQLException

import static au.org.ala.volunteer.jooq.Tables.PROJECT
import static au.org.ala.volunteer.jooq.Tables.SHADOW_FILE_DESCRIPTOR
import static au.org.ala.volunteer.jooq.Tables.TASK_DESCRIPTOR
import static au.org.ala.volunteer.jooq.Tables.TASK_DESCRIPTOR_ERROR
import static au.org.ala.volunteer.jooq.tables.Multimedia.MULTIMEDIA
import static au.org.ala.volunteer.jooq.tables.Task.TASK

class TaskLoadServiceSpec extends Specification implements ServiceUnitTest<TaskLoadService>, DataTest {

    @TempDir
    File imageDirectory

    DSLContext create
    List<String> statements = []
    boolean failTaskDelete
    TaskService taskService = Mock()
    S3Service s3Service = Mock()

    void setup() {
        mockDomains(Project)
        service.taskService = taskService
        service.s3Service = s3Service
        service.grailsApplication.config.aws.s3.enabled = true
        service.groovyPageRenderer = new Expando(render: { Map args -> 'Failed uploads' })
        service.messageSource = new StaticMessageSource()

        def image = new File(imageDirectory, 'image.jpg')
        image.text = 'image'

        // Keep image processing out of the test; exercise the real upload and rollback steps.
        service.@taskLoadStepImportImage = { DSLContext context, List<TaskLoadService.LoadStatus> statuses ->
            statuses.each { status ->
                context.insertInto(MULTIMEDIA, MULTIMEDIA.ID, MULTIMEDIA.TASK_ID)
                        .values(3L, status.taskId).execute()
                status.mediaLoadStatus.multimediaRecord = new MultimediaRecord().with {
                    id = 3L
                    taskId = status.taskId
                    it
                }
                status.mediaLoadStatus.fileMap = new TaskService.FileMap(
                        localPath: image.absolutePath, raw: image.name, contentType: 'image/jpeg')
            }
        }

        def records = DSL.using(SQLDialect.POSTGRES)
        MockDataProvider provider = { execution ->
            def sql = execution.sql()
            statements.add(sql)
            if (sql.startsWith('update "public"."task_descriptor"')) {
                def jobs = records.newResult(TASK_DESCRIPTOR)
                jobs.add(records.newRecord(TASK_DESCRIPTOR).with {
                    id = 1L
                    projectId = 10L
                    externalIdentifier = 'image.jpg'
                    imageUrl = 'https://example.org/image.jpg'
                    fields = JSONB.valueOf('[]')
                    replaceDuplicates = false
                    retriesRemaining = 2
                    it
                })
                return [new MockResult(1, jobs)] as MockResult[]
            }
            if (sql.startsWith('select "public"."task"."project_id"')) {
                return [new MockResult(0, records.newResult(TASK.PROJECT_ID, TASK.EXTERNAL_IDENTIFIER))] as MockResult[]
            }
            if (sql.contains('from "public"."project"')) {
                def projects = records.newResult(PROJECT)
                projects.add(records.newRecord(PROJECT).with {
                    id = 10L
                    name = 'Test project'
                    extractImageExifData = false
                    it
                })
                return [new MockResult(1, projects)] as MockResult[]
            }
            if (sql.startsWith('insert into "public"."task"')) {
                def tasks = records.newResult(TASK)
                tasks.add(records.newRecord(TASK).with {
                    id = 2L
                    projectId = 10L
                    externalIdentifier = 'image.jpg'
                    it
                })
                return [new MockResult(1, tasks)] as MockResult[]
            }
            if (sql.contains('from "public"."shadow_file_descriptor"')) {
                return [new MockResult(0, records.newResult(SHADOW_FILE_DESCRIPTOR))] as MockResult[]
            }
            if (sql.startsWith('select ') && sql.contains('from "public"."task_descriptor_error"')) {
                return [new MockResult(0, records.newResult(TASK_DESCRIPTOR_ERROR))] as MockResult[]
            }
            if (sql.startsWith('delete from "public"."task"') && failTaskDelete) {
                throw new SQLException('Task deletion failed')
            }
            if (sql.startsWith('insert into "public"."multimedia"') ||
                    sql.startsWith('delete from "public"."multimedia"') ||
                    sql.startsWith('delete from "public"."task"') ||
                    sql.startsWith('update "public"."multimedia"') ||
                    sql.startsWith('delete from "public"."task_descriptor"') ||
                    sql.startsWith('insert into "public"."task_descriptor_error"')) {
                return [new MockResult(1)] as MockResult[]
            }
            throw new AssertionError("Unexpected SQL: ${sql}")
        } as MockDataProvider
        create = DSL.using(new MockConnection(provider), SQLDialect.POSTGRES)
        service.jooqContext = { -> create }
    }

    @Unroll
    void "failed S3 upload deletes database records when file cleanup fails: #cleanupFails"() {
        given:
        def emailService = Mock(EmailService)
        service.emailService = emailService
        def uploadFailure = S3Exception.builder().message('Invalid access key').statusCode(403).build()

        when:
        def dequeued = service.doTaskLoadIteration(10L)

        then:
        1 * taskService.getImageMetaDataFromFile(_, _, _) >> new ImageMetaData()
        1 * s3Service.uploadFileWithMetadata(_, _, _, _) >> { throw uploadFailure }
        1 * taskService.rollbackMultimediaTransaction('https://example.org/image.jpg', 10L, 2L, 3L) >> {
            assert statements.any { it.startsWith('delete from "public"."multimedia"') }
            assert statements.any { it.startsWith('delete from "public"."task"') }
            if (cleanupFails) {
                throw new IOException('S3 cleanup failed: Invalid access key')
            }
        }
        1 * emailService.pushMessageOnQueue(_, _, 'Failed uploads', 30)
        dequeued == 1
        statements.count { it.startsWith('delete from "public"."multimedia"') } == 1
        statements.count { it.startsWith('delete from "public"."task"') } == 1
        statements.any { it.startsWith('insert into "public"."task_descriptor_error"') }
        !statements.any { it.startsWith('delete from "public"."task_descriptor"') }

        where:
        cleanupFails << [true, false]
    }

    void "successful S3 upload retains task records and completes the queue entry"() {
        given:
        def stagingService = Mock(StagingService)
        service.stagingService = stagingService
        def emailService = Mock(EmailService)
        service.emailService = emailService

        when:
        def dequeued = service.doTaskLoadIteration(10L)

        then:
        1 * taskService.getImageMetaDataFromFile(_, _, _) >> new ImageMetaData()
        1 * s3Service.uploadFileWithMetadata(_, _, _, _)
        1 * stagingService.unstageImage(10L, 'image.jpg') >> true
        0 * taskService.rollbackMultimediaTransaction(_, _, _, _)
        0 * emailService.pushMessageOnQueue(_, _, _, _)
        dequeued == 1
        statements.any { it.startsWith('update "public"."multimedia"') }
        statements.any { it.startsWith('delete from "public"."task_descriptor"') }
        !statements.any { it.startsWith('delete from "public"."multimedia"') }
        !statements.any { it.startsWith('delete from "public"."task"') }
        !statements.any { it.startsWith('insert into "public"."task_descriptor_error"') }
    }

    void "database rollback failure aborts the transaction instead of committing a failed task"() {
        given:
        failTaskDelete = true
        def statuses = []
        def transaction = service.@taskLoadTransaction

        when:
        create.transactionResult(transaction.curry(statuses, 10L) as TransactionalCallable<Integer>)

        then:
        1 * taskService.getImageMetaDataFromFile(_, _, _) >> new ImageMetaData()
        1 * s3Service.uploadFileWithMetadata(_, _, _, _) >> { throw new IOException('Upload failed') }
        0 * taskService.rollbackMultimediaTransaction(_, _, _, _)
        def exception = thrown(DataAccessException)
        exception.cause instanceof SQLException
        exception.cause.message == 'Task deletion failed'
        !statements.any { it.startsWith('insert into "public"."task_descriptor_error"') }
    }
}
