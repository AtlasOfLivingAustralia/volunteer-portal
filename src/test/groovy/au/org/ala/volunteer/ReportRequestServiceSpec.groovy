package au.org.ala.volunteer

import grails.plugins.csv.CSVMapReader
import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import spock.lang.Specification
import spock.lang.TempDir
import spock.util.mop.ConfineMetaClassChanges

import java.text.SimpleDateFormat

@ConfineMetaClassChanges([CASRoles, User, Transcription, Task, ViewedTask, UserRole])
class ReportRequestServiceSpec extends Specification implements ServiceUnitTest<ReportRequestService>, DataTest {

    @TempDir
    File directory

    Date startDate = new SimpleDateFormat('dd/MM/yyyy').parse('01/01/2026')
    Date endDate = new SimpleDateFormat('dd/MM/yyyy').parse('02/01/2026')

    def setup() {
        mockDomains(ReportRequest, User, Transcription, Task, ViewedTask, UserRole)
        grailsApplication.config.images.home = directory.absolutePath
        service.grailsApplication = grailsApplication
        new File(directory, 'reports').mkdir()
        service.metaClass.getUserDetails = { List userIds -> [:] }
        CASRoles.metaClass.static.getROLE_ADMIN = { -> 'ROLE_VP_ADMIN' }
        CASRoles.metaClass.static.getROLE_VALIDATOR = { -> 'ROLE_VP_VALIDATOR' }
    }

    def "tagged report streams more than 200000 transcriptions for one user"() {
        given:
        int total = 200001
        int written = 0
        int queries = 0
        service.metaClass.loadTaggedUsers = { Long labelId, Long lastId ->
            assert labelId == 7L
            lastId == 0 ? [[id: 1L, userId: 'u1', displayName: 'User', email: 'u1@example.org']] : []
        }
        service.metaClass.loadTranscribeTimes = { List userIds, Date start, Date end ->
            assert userIds == ['u1']
            assert start == startDate
            assert end == endDate
            [u1: 7200L]
        }
        service.metaClass.loadTranscriptions = { String userId, Date start, Date end, Long lastId ->
            assert userId == 'u1'
            assert start == startDate
            assert end == endDate
            assert written == lastId
            queries++
            if (lastId == total) return []
            long last = Math.min(lastId + ReportRequestService.REPORT_BATCH_SIZE, total)
            ((lastId + 1)..last).collect { [it, 'Institution', 'Expedition', it, startDate] }
        }
        def writer = new CSVHeadingsWriter(Writer.nullWriter(), {
            'task_id' { row ->
                assert row.size() == 8
                assert row[0..3] == ['u1', 'User', 'u1@example.org', '2.00']
                assert row[6] == ++written
                row[6]
            }
        })

        when:
        service.writeTaggedUsers(writer, 7L, startDate, endDate)

        then:
        written == total
        queries == Math.ceil(total / (double) ReportRequestService.REPORT_BATCH_SIZE) + 1
    }

    def "tagged report pages users and writes nodata for users without history"() {
        given:
        List rows = []
        List cursors = []
        service.metaClass.loadTaggedUsers = { Long labelId, Long lastId ->
            cursors << lastId
            if (lastId >= 251) return []
            ((lastId + 1)..Math.min(lastId + 250, 251)).collect {
                [id: it as Long, userId: "u${it}".toString(), displayName: "User ${it}", email: "u${it}@example.org"]
            }
        }
        service.metaClass.loadTranscribeTimes = { List ids, Date start, Date end ->
            assert ids.size() <= ReportRequestService.REPORT_BATCH_SIZE
            [:]
        }
        service.metaClass.loadTranscriptions = { String id, Date start, Date end, Long lastId -> [] }
        def writer = capturingWriter(rows)

        when:
        service.writeTaggedUsers(writer, 7L, startDate, endDate)

        then:
        cursors == [0L, 250L, 251L]
        rows.size() == 251
        rows.first() == ['u1', 'User 1', 'u1@example.org', '.00', 'nodata', 'nodata', 'nodata', 'nodata']
        rows.last()[0] == 'u251'
    }

    def "all users are sorted across batches with batched enrichment and unchanged columns"() {
        given:
        List rows = []
        List detailBatchSizes = []
        service.metaClass.loadUserIds = { Long lastId ->
            if (lastId >= 251) return []
            ((lastId + 1)..Math.min(lastId + 250, 251)).collect { [it as Long, "u${it}".toString()] }
        }
        service.metaClass.loadTranscriptionCounts = { List ids ->
            assert ids.size() <= ReportRequestService.REPORT_BATCH_SIZE
            ids.collectEntries { [(it): it == 'u251' ? 200001L : (it == 'u1' ? 1L : 0L)] }
        }
        service.metaClass.loadAllUsers = { List ids ->
            assert ids.size() <= ReportRequestService.REPORT_BATCH_SIZE
            ids.reverse().collect {
                [id: it, userId: "u${it}".toString(), displayName: "User ${it}".toString(),
                 email: "u${it}@example.org".toString(), organisation: 'Local organisation', created: startDate]
            }
        }
        service.metaClass.getUserDetails = { List ids ->
            detailBatchSizes << ids.size()
            [users: [u251: [userId: 'remote251', userName: 'remote@example.org', displayName: 'Remote',
                           organisation: 'Remote organisation', city: 'Sydney', state: 'NSW',
                           roles: [CASRoles.ROLE_ADMIN, CASRoles.ROLE_VALIDATOR]]]]
        }
        service.metaClass.loadUserActivity = { List ids ->
            assert ids.size() <= ReportRequestService.REPORT_BATCH_SIZE
            [validated: [u251: 9L], lastActive: [u251: endDate], projects: [u251: 3L],
             roles: [u251: [BVPRole.INSTITUTION_ADMIN, BVPRole.VALIDATOR, BVPRole.FORUM_MODERATOR]]]
        }

        when:
        service.writeAllUsers(capturingWriter(rows))

        then:
        detailBatchSizes == [250, 1]
        rows.size() == 251
        rows[0] == ['remote251', 'remote@example.org', 'Remote', 'Remote organisation', 'Sydney, NSW',
                    200001L, 9L, endDate, 3L, startDate, true, true, true, true, true]
        rows[1][0] == 'u1'
        rows[2][0] == 'u2'
        rows.last()[0] == 'u250'
        rows.last()[5..8] == [0L, 0, null, 0]
        rows.last()[10..14] == [false, false, false, false, false]
    }

    def "tagged CSV preserves headings unicode quoting and inclusive end date"() {
        given:
        def request = request(7L)
        service.metaClass.loadTaggedUsers = { Long labelId, Long lastId ->
            lastId == 0 ? [[id: 1L, userId: 'u1', displayName: 'Ren\u00e9, "R"', email: 'u@example.org']] : []
        }
        service.metaClass.loadTranscribeTimes = { List ids, Date start, Date end -> [u1: 3600L] }
        service.metaClass.loadTranscriptions = { String id, Date start, Date end, Long lastId ->
            assert new SimpleDateFormat('dd/MM/yyyy HH:mm:ss').format(end) == '02/01/2026 23:59:59'
            lastId == 0 ? [[1L, 'Institution', 'Expedition', 8L, startDate]] : []
        }

        when:
        service.userReport(request)
        String csv = reportFile(request).getText('UTF-8')
        List rows = new CSVMapReader(new StringReader(csv.substring(1))).readAll()

        then:
        csv.startsWith('\uFEFF')
        rows.size() == 1
        rows[0].keySet().toList() == ['user_id', 'display_name', 'email', 'hours_transcribed',
                                    'task_institution', 'task_expedition', 'task_id', 'date_transcribed']
        rows[0].display_name == 'Ren\u00e9, "R"'
        rows[0].hours_transcribed == '1.00'
        rows[0].task_id == '8'
    }

    def "empty all-user report contains headings"() {
        given:
        def request = request(null)
        service.metaClass.loadUserIds = { Long lastId -> [] }

        when:
        service.userReport(request)
        String csv = reportFile(request).getText('UTF-8')

        then:
        csv.contains('"transcribed_count","validated_count","last_activity"')
        !csv.contains('\n')
    }

    def "report is completed only after generation has closed its file"() {
        given:
        def request = request(null)
        service.metaClass.loadPendingReports = { -> [request] }
        service.metaClass.loadUserIds = { Long lastId -> [] }
        boolean completed = false
        service.metaClass.completeReport = { Long id ->
            assert id == request.id
            assert reportFile(request).getText('UTF-8').endsWith('"is_forum_mod"')
            completed = true
        }

        when:
        service.processPendingReportRequests()

        then:
        completed
    }

    def "generation failures remain pending and propagate"() {
        given:
        def request = request(null)
        service.metaClass.loadPendingReports = { -> [request] }
        service.metaClass.loadUserIds = { Long lastId -> throw new IOException('Query failed') }
        boolean completed = false
        service.metaClass.completeReport = { Long id -> completed = true }

        when:
        service.processPendingReportRequests()

        then:
        def failure = thrown(IOException)
        failure.message == 'Query failed'
        !completed
        !service.checkReportFile(request)
    }

    def "failed CSV writes propagate and do not complete reports"() {
        given:
        def request = request(null)
        service.metaClass.loadPendingReports = { -> [request] }
        reportFile(request).mkdir()
        boolean completed = false
        service.metaClass.completeReport = { Long id -> completed = true }

        when:
        service.processPendingReportRequests()

        then:
        thrown(IOException)
        !completed
    }

    def "transcription queries use scalar projections user and date filters and bounded ID paging"() {
        given:
        List calls = []
        Transcription.metaClass.static.executeQuery = { String hql, Map params, Map options ->
            calls << [hql: hql, params: params, options: options]
            [[251L, 'Institution', 'Expedition', 8L, startDate]]
        }
        Transcription.metaClass.static.executeQuery = { String hql, Map params ->
            calls << [hql: hql, params: params]
            [['u1', 7200L]]
        }

        when:
        def rows = service.loadTranscriptions('u1', startDate, endDate, 250L)
        def times = service.loadTranscribeTimes(['u1'], startDate, endDate)
        def counts = service.loadTranscriptionCounts(['u1'])

        then:
        rows == [[251L, 'Institution', 'Expedition', 8L, startDate]]
        times == [u1: 7200L]
        counts == [u1: 7200L]
        calls[0].hql.contains('select t.id, i.name, p.name, t.task.id, t.dateFullyTranscribed')
        calls[0].hql.contains('t.fullyTranscribedBy = :userId and t.id > :lastId')
        calls[0].hql.contains('t.dateFullyTranscribed >= :startDate and t.dateFullyTranscribed <= :endDate')
        calls[0].hql.contains('order by t.id')
        calls[0].params == [userId: 'u1', startDate: startDate, endDate: endDate, lastId: 250L]
        calls[0].options == [max: ReportRequestService.REPORT_BATCH_SIZE]
        calls[1].hql.contains('sum(t.timeToTranscribe)')
        calls[1].hql.contains('t.fullyTranscribedBy in (:userIds)')
        calls[1].params == [userIds: ['u1'], startDate: startDate, endDate: endDate]
        calls[2].hql.contains('count(t.id)')
        calls[2].params == [userIds: ['u1']]
    }

    def "user queries page scalar data and filter labels in the database"() {
        given:
        List calls = []
        User.metaClass.static.executeQuery = { String hql, Map params, Map options ->
            calls << [hql: hql, params: params, options: options]
            []
        }
        User.metaClass.static.executeQuery = { String hql, Map params ->
            calls << [hql: hql, params: params]
            []
        }

        when:
        service.loadTaggedUsers(7L, 250L)
        service.loadUserIds(250L)
        service.loadAllUsers([251L])

        then:
        calls[0].hql.contains('select new map(')
        calls[0].hql.contains('join u.labels l')
        calls[0].hql.contains('l.id = :labelId and u.id > :lastId')
        calls[0].params == [labelId: 7L, lastId: 250L]
        calls[0].options == [max: ReportRequestService.REPORT_BATCH_SIZE]
        calls[1].hql.contains('select u.id, u.userId')
        calls[1].hql.contains('u.id > :lastId order by u.id')
        calls[1].params == [lastId: 250L]
        calls[1].options == [max: ReportRequestService.REPORT_BATCH_SIZE]
        calls[2].hql.contains('select new map(')
        calls[2].params == [ids: [251L]]
    }

    def "activity and roles are aggregated only for the current batch"() {
        given:
        Task.metaClass.static.executeQuery = { String hql, Map params ->
            assert hql.contains('t.fullyValidatedBy in (:userIds)')
            assert params == [userIds: ['u1']]
            [['u1', 2L]]
        }
        ViewedTask.metaClass.static.executeQuery = { String hql, Map params ->
            assert hql.contains('v.userId in (:userIds)')
            assert params == [userIds: ['u1']]
            [['u1', endDate]]
        }
        Transcription.metaClass.static.executeQuery = { String hql, Map params ->
            assert hql.contains('count(distinct t.project.id)')
            assert hql.contains('t.fullyTranscribedBy in (:userIds)')
            assert params == [userIds: ['u1']]
            [['u1', 3L]]
        }
        UserRole.metaClass.static.executeQuery = { String hql, Map params ->
            assert hql.contains('select distinct r.user.userId, r.role.name')
            assert params == [userIds: ['u1']]
            [['u1', BVPRole.VALIDATOR], ['u1', BVPRole.FORUM_MODERATOR]]
        }

        when:
        def result = service.loadUserActivity(['u1'])

        then:
        result == [validated: [u1: 2L], lastActive: [u1: endDate], projects: [u1: 3L],
                   roles: [u1: [BVPRole.VALIDATOR, BVPRole.FORUM_MODERATOR]]]
    }

    private ReportRequest request(Long labelId) {
        def request = new ReportRequest(reportName: ReportRequestService.REPORT_NAME_USER,
                reportParams: [dateStart: '01/01/2026', dateEnd: '02/01/2026', labelFilter: labelId])
        request.id = 1L
        request
    }

    private File reportFile(ReportRequest request) {
        new File(directory, "reports/user-${request.id}.csv")
    }

    private CSVHeadingsWriter capturingWriter(List rows) {
        new CSVHeadingsWriter(Writer.nullWriter(), {
            'row' { row -> rows << row; '' }
        })
    }
}
