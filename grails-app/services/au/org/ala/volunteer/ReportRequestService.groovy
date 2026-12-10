package au.org.ala.volunteer

import grails.gorm.transactions.NotTransactional
import grails.gorm.transactions.Transactional
import groovy.time.TimeCategory
import groovy.util.logging.Slf4j

import java.text.DecimalFormat
import java.text.SimpleDateFormat
import java.time.LocalDate
import java.time.ZoneId

@Slf4j
@Transactional
class ReportRequestService {

    def grailsApplication
    def taskService
    def authService
    def settingsService
    def projectService
    def institutionService
    def userService

    static final String FILE_DIR_HOME = "reports"
    static final String NO_DATA = "nodata"

    static final String REPORT_NAME_USER = "user"
    static final String REPORT_NAME_PROJECT_SUMMARY = "project-summary"
    static final int REPORT_BATCH_SIZE = 250

    /**
     * Returns the report directory name. See setting <code>images.home</code>
     * @return the report directory name.
     */
    String getReportDirectory() {
        return grailsApplication.config.getProperty('images.home', String) + "/" + FILE_DIR_HOME
    }

    /**
     * Returns the reports filename. Generated from the reports name, ID and file extension (Defaults to csv).
     * @param reportRequest the report request
     * @param fileExtension the file extension, defaults to 'csv'.
     * @return the generated filename.
     */
    String getReportFilename(ReportRequest reportRequest, String fileExtension = 'csv') {
        return "${reportRequest.reportName}-${reportRequest.id}.${fileExtension}"
    }

    /**
     * Returns the filepath for the report file.
     * @param name the name of the file.
     * @return the filepath.
     */
    String createFilePath(String name) {
        return reportDirectory + "/" + name
    }

    private final Closure taggedUserReportColumnsDef = {
        'user_id' { it[0] }
        'display_name' { it[1] }
        'email' { it[2] }
        'hours_transcribed' { it[3] }
        'task_institution' { it[4] }
        'task_expedition' { it[5] }
        'task_id' { it[6] }
        'date_transcribed' { it[7] }
    }

    private final Closure allUserReportColumnsDef = {
        'user_id' { it[0] }
        'email' { it[1] }
        'display_name' { it[2] }
        'organisation' { it[3] }
        'location' { it[4] }
        'transcribed_count' { it[5] }
        'validated_count' { it[6] }
        'last_activity' { it[7] ?: NO_DATA }
        'projects_count' { it[8] }
        'volunteer_since' { it[9] }
        'is_admin' { it[10] }
        'is_institution_admin' { it[11] }
        'is_ala_validator' { it[12] }
        'is_validator' { it[13] }
        'is_forum_mod' { it[14] }
    }

    private final Closure projectSummaryColumnsDef = {
        'Expedition Id' { it.project.id }
        'Expedtion Name' { it.project.featuredLabel }
        'Institution' { it.project.institution ? it.project.institution.name : it.project.featuredOwner }
        'Institution Id' { it.project.institution?.id ?: "" }
        'Inactive' { it.project.inactive ? "t" : "f" }
        'Template' { it.project.template?.name }
        'Expedition Type' { it.project.projectType?.name ?: "<unknown>" }
        'Tasks' { it.summary?.taskCount ?: 0 }
        'Transcribed Tasks' { it.summary?.transcribedCount ?: 0 }
        'Validated Tasks' { it.summary?.validatedCount ?: 0 }
        'Percent Transcribed' { it.summary?.percentTranscribed }
        'Percent Validated' { it.summary?.percentValidated }
        'Active Transcribers' { it.summary?.transcriberCount }
        'Active Validators' { it.summary?.validatorCount }
        'Transcription Start Date' { dateStr(it.dates?.transcribeStartDate) }
        'Transcription End Date' { dateStr(it.dates?.transcribeEndDate) }
        'Time taken (Transcribe)' { daysBetween(it.dates?.transcribeStartDate, it.dates?.transcribeEndDate) }
        'Validation Start Date' { dateStr(it.dates?.validateStartDate) }
        'Validation End Date' { dateStr(it.dates?.validateEndDate) }
        'Time taken (Validate)' { daysBetween(it.dates?.validateStartDate, it.dates?.validateEndDate) }
    }

    private final Closure dateStr = { Date d ->
        def sdf = new SimpleDateFormat("yyyy-MM-dd")
        if (d) {
            return sdf.format(d)
        }
        return ""
    }

    private final Closure daysBetween = { Date d1, Date d2 ->
        if (d1 && d2) {
            return TimeCategory.minus(d2, d1).days
        }
        return ""
    }

    /**
     * Job execute method, processing pending report generation requests
     */
    @NotTransactional
    def processPendingReportRequests() {
        log.debug("ReportRequestService: Process Pending Report Requests")
        def dir = new File(reportDirectory)
        if (!dir.isDirectory() && !dir.mkdirs()) {
            throw new IOException("Cannot create report directory: ${dir}")
        }
        def pendingReports = loadPendingReports()
        if (!pendingReports) return
        def report = pendingReports.first()
        log.info("Running Report: ${report.printReportParams()}")
        switch(report.reportName) {
            case REPORT_NAME_USER:
                log.debug("Loading User report")
                userReport(report)
                break
            case REPORT_NAME_PROJECT_SUMMARY:
                log.debug("Loading Project Summary report")
                projectSummaryReport(report)
                break
            default:
                throw new IllegalArgumentException("Unknown report: ${report.reportName}")
        }
        completeReport(report.id)
    }

    @Transactional
    List<ReportRequest> loadPendingReports() {
        ReportRequest.findAllByDateCompletedIsNull([sort: "dateCreated", order: "asc", max: 1])
    }

    @Transactional
    void completeReport(Long reportId) {
        ReportRequest.get(reportId).with {
            dateCompleted = new Date()
            save(flush: true, failOnError: true)
        }
    }

    /**
     * Job execute method to clean up report directory.
     */
    @Transactional
    def cleanUpReports() {
        log.info("ReportRequestService: Clean up reports directory")
        def dir = new File(reportDirectory)
        if (!dir.exists()) {
            dir.mkdirs()
            return
        }

        def ageInWeeks = settingsService.getSetting(SettingDefinition.ReportCleanupAge) as Integer
        def cleanupEnabled = settingsService.getSetting(SettingDefinition.ReportCleanupEnabled) as Boolean
        final int _day = 1
        final int _week = 7 * _day

        if (cleanupEnabled) {
            LocalDate startDate = LocalDate.now().minusDays(ageInWeeks * _week)
            //LocalDate startDate = LocalDate.now().minusDays(1)
            Date date = Date.from(startDate.atStartOfDay(ZoneId.systemDefault()).toInstant())
            log.debug("Looking for reports older than ${date}")
            def oldReports = ReportRequest.findAllByDateArchivedIsNullAndDateCompletedLessThan(date)
            int count = 0
            oldReports.each { report ->
                log.debug("Deleting report file for: ${report.fileName}")
                def fileName = getReportFilename(report)
                def filePath = createFilePath(fileName)
                def csvFile = new File(filePath)

                if (csvFile.exists()) {
                    csvFile.delete()
                    count++
                }

                report.dateArchived = new Date()
                report.save(flush: true, failOnError: true)
            }
            log.info("Deleted (${count}) files.")
        } else {
            log.warn("Report cleanup has been disabled in the Advanced settings.")
        }

        log.info("Finished Clean up")
    }

    /**
     * Checks if the report file still exists on the system. Returns the filepath to the file if it exists, null if
     * it does not.
     * @param reportRequest the report being checked
     * @return the filepath if file exists or null if it doesn't
     */
    def checkReportFile(ReportRequest reportRequest) {
        log.debug("Checking report file")
        def fileName = getReportFilename(reportRequest, 'csv')
        def filePath = createFilePath(fileName)
        def csvFile = new File(filePath)
        return reportRequest.dateCompleted && csvFile.exists() ? fileName : null
    }

    /**
     * Returns the web version of the file path for a report.
     * @return
     */
    def getReportUrlPrefix() {
        String serverUrl = grailsApplication.config.getProperty('server.url', String)
        String urlPrefix = grailsApplication.config.getProperty('images.urlPrefix', String)
        "${serverUrl}/${urlPrefix}reports/"
    }

    /**
     * Set up method for the file for reporting.
     * @param reportRequest the report request
     * @return the File object for writing.
     */
    private def setupFile(ReportRequest reportRequest) {
        def fileName = getReportFilename(reportRequest)
        def filePath = createFilePath(fileName)
        def csvFile = new File(filePath)

        csvFile
    }

    /**
     * Generates a user report for a given set of parameters.
     * @param reportRequest the report request to generate
     */
    @NotTransactional
    def userReport(ReportRequest reportRequest) {
        log.debug("User report running...")
        def csvFile = setupFile(reportRequest)

        // Report Parameters
        def params = reportRequest.reportParams
        def startDate = new SimpleDateFormat(DateConstants.DATE_FORMAT_SHORT).parse(params.get('dateStart') as String)
        def endDate = new SimpleDateFormat(DateConstants.DATE_FORMAT_SHORT).parse(params.get('dateEnd') as String)
        use (TimeCategory) {
            endDate = endDate + 23.hour + 59.minute + 59.second
        }
        Long labelId = params.labelFilter && params.labelFilter != "null" ? params.labelFilter as Long : null

        csvFile.withWriter('UTF-8') { writer ->
            def csvWriter = new CSVHeadingsWriter(writer, labelId ? taggedUserReportColumnsDef : allUserReportColumnsDef)
            csvWriter.writeHeadings()
            if (labelId) {
                writeTaggedUsers(csvWriter, labelId, startDate, endDate)
            } else {
                writeAllUsers(csvWriter)
            }
        }
        log.debug("User report completed.")
    }

    @NotTransactional
    void writeTaggedUsers(CSVHeadingsWriter writer, Long labelId, Date startDate, Date endDate) {
        long lastUserId = 0
        while (true) {
            List<Map> users = loadTaggedUsers(labelId, lastUserId)
            if (!users) break
            def details = getUserDetails(users*.userId)
            def times = loadTranscribeTimes(users*.userId, startDate, endDate)
            for (Map user : users) {
                def remote = details?.users?.get(user.userId)
                def userInfo = [remote?.userId ?: user.userId,
                                remote?.displayName ?: user.displayName,
                                remote?.userName ?: user.email,
                                new DecimalFormat("#.00").format((times[user.userId] ?: 0) / 3600)]
                long lastTranscriptionId = 0
                boolean hasTranscriptions = false
                while (true) {
                    List rows = loadTranscriptions(user.userId, startDate, endDate, lastTranscriptionId)
                    if (!rows) break
                    for (def row : rows) {
                        writer << userInfo + row[1..4]
                    }
                    hasTranscriptions = true
                    lastTranscriptionId = rows.last()[0] as Long
                }
                if (!hasTranscriptions) {
                    writer << userInfo + [NO_DATA, NO_DATA, NO_DATA, NO_DATA]
                }
            }
            lastUserId = users.last().id as Long
        }
    }

    @NotTransactional
    void writeAllUsers(CSVHeadingsWriter writer) {
        // Keep only sort keys across batches, not user profiles or CSV rows.
        List counts = []
        long lastId = 0
        while (true) {
            List ids = loadUserIds(lastId)
            if (!ids) break
            Map transcribed = loadTranscriptionCounts(ids.collect { it[1] })
            counts.addAll(ids.collect { [it[0], transcribed[it[1]] ?: 0L] })
            lastId = ids.last()[0] as Long
        }
        counts.sort { a, b -> (b[1] <=> a[1]) ?: (a[0] <=> b[0]) }
        for (int offset = 0; offset < counts.size(); offset += REPORT_BATCH_SIZE) {
            List batch = counts.subList(offset, Math.min(offset + REPORT_BATCH_SIZE, counts.size()))
            Map usersById = loadAllUsers(batch.collect { it[0] }).collectEntries { [(it.id): it] }
            List<Map> users = batch.findAll { usersById.containsKey(it[0]) }.collect { entry ->
                Map user = usersById[entry[0]]
                user.transcribedCount = entry[1]
                user
            }
            if (!users) continue
            def details = getUserDetails(users*.userId)
            def activity = loadUserActivity(users*.userId)
            for (Map user : users) {
                def remote = details?.users?.get(user.userId)
                def location = (remote?.city && remote?.state) ? "${remote.city}, ${remote.state}" :
                        (remote?.city ?: remote?.state ?: '')
                def roles = ((activity.roles[user.userId] ?: []) + (remote?.roles ?: [])).toSet()
                writer << [remote?.userId ?: user.userId,
                           remote?.userName ?: user.email,
                           remote?.displayName ?: user.displayName,
                           remote?.organisation ?: user.organisation ?: '',
                           location,
                           user.transcribedCount,
                           activity.validated[user.userId] ?: 0,
                           activity.lastActive[user.userId],
                           activity.projects[user.userId] ?: 0,
                           user.created,
                           roles.any { it in ['ROLE_ADMIN', CASRoles.ROLE_ADMIN] },
                           roles.contains(BVPRole.INSTITUTION_ADMIN),
                           roles.contains(CASRoles.ROLE_VALIDATOR),
                           roles.contains(BVPRole.VALIDATOR),
                           roles.contains(BVPRole.FORUM_MODERATOR)]
            }
        }
    }

    /**
     * Project Summary report (migrated from AdminController)
     * @param reportRequest the report request.
     */
    def projectSummaryReport(ReportRequest reportRequest) {
        log.debug("Project Summary report running...")

        def csvFile = setupFile(reportRequest)
        def projects
        def user = User.get(reportRequest.requestUser.id)
        def userLevel = UserService.USER_LEVEL_USER
        if (reportRequest.reportParams != null) {
            userLevel = reportRequest.reportParams.get("userLevel")
            log.debug("userLevel: ${userLevel}")
        }

        def institutionList = []
        if (userLevel == UserService.USER_LEVEL_INSTITUTION) {
            institutionList.addAll(userService.getAdminInstitutionList(user))
            projects = institutionService.listProjectsForInstititutionList(institutionList)
        } else {
            projects = Project.list([sort:'id'])
        }

        def dates = taskService.getProjectDates()

        def projectSummaries = projectService.getAllProjectSummaries(institutionList, true)
        def summaryMap = projectSummaries.projectRenderList.collectEntries { [(it.project.id) : it ] }

        def data = projects.collect { project ->
            def summary = summaryMap[project.id]
            [project: project, summary: summary, dates: dates[project.id]]
        }

        csvFile.withWriter('UTF-8') { writer ->
            def csvWriter = new CSVHeadingsWriter(writer, projectSummaryColumnsDef)
            for (def row : data) {
                csvWriter << row
            }
        }
        log.debug("Project Summary report completed.")
    }

    /**
     * Dynamic query for selecting reports based on provided status or report filters.
     * @param statusFilter the status filter if any. Accepted values: all, active and archived.
     * @param reportFilter the report filter if any
     * @param params Map of query parameters such as <code>sortColumn</code>, <code>sortOrder</code>, <code>max</code>,
     * and <code>offset</code>.
     * @return Map: {@code[reportList: List<ReportRequest>, reportCount: Integer]}
     */
    def getReportsForAdmin(def params) {
        def fetchReports = {
            if (params.statusFilter) {
                switch (params.statusFilter) {
                    case 'active':
                        and {
                            isNotNull('dateCompleted')
                            isNull('dateArchived')
                        }
                        break
                    case 'archived':
                        isNotNull('dateArchived')
                        break
                }
            }
            if (params.reportFilter) {
                eq('reportName', params.reportFilter)
            }
            if (params.userFilter) {
                eq('requestUser', params.userFilter)
            }
        }

        log.debug("params: ${params}")

        def results = ReportRequest.createCriteria().list() {
            fetchReports.delegate = delegate
            fetchReports()
            if (params.max) {
                maxResults(params.get('max') as int)
            }
            if (params.offset) {
                firstResult(params.get('offset') as int)
            }
            if (params.sortColumn) {
                order(params.sortColumn as String, params.sortOrder as String)
            }
        } as List<ReportRequest>

        int resultCount = ReportRequest.createCriteria().get() {
            fetchReports.delegate = delegate
            fetchReports()
            projections {
                count('id')
            }
        }

        [reportList: results, count: resultCount]
    }

    /**
     * Returns a list of distinct report names from the {@link ReportRequest} table.
     * @return a {@code List<String>} of report names.
     */
    def getReportNames() {
        def reportNames = ReportRequest.createCriteria().list() {
            projections {
                distinct('reportName')
            }
        } as List<String>

        reportNames
    }

    @Transactional(readOnly = true)
    List<Map> loadTaggedUsers(Long labelId, Long lastId) {
        User.executeQuery('''
            select new map(u.id as id, u.userId as userId, u.email as email, u.displayName as displayName)
            from User u join u.labels l
            where l.id = :labelId and u.id > :lastId
            order by u.id
        ''', [labelId: labelId, lastId: lastId], [max: REPORT_BATCH_SIZE])
    }

    @Transactional(readOnly = true)
    List loadUserIds(Long lastId) {
        User.executeQuery('''
            select u.id, u.userId from User u where u.id > :lastId order by u.id
        ''', [lastId: lastId], [max: REPORT_BATCH_SIZE])
    }

    @Transactional(readOnly = true)
    Map loadTranscriptionCounts(List<String> userIds) {
        Transcription.executeQuery('''
            select t.fullyTranscribedBy, count(t.id) from Transcription t
            where t.fullyTranscribedBy in (:userIds) group by t.fullyTranscribedBy
        ''', [userIds: userIds]).collectEntries { [(it[0]): it[1]] }
    }

    @Transactional(readOnly = true)
    List<Map> loadAllUsers(List<Long> ids) {
        User.executeQuery('''
            select new map(u.id as id, u.userId as userId, u.email as email,
                u.displayName as displayName, u.organisation as organisation, u.created as created)
            from User u where u.id in (:ids)
        ''', [ids: ids])
    }

    @Transactional(readOnly = true)
    Map loadUserActivity(List<String> userIds) {
        def validated = Task.executeQuery('''
            select t.fullyValidatedBy, count(t.id) from Task t
            where t.fullyValidatedBy in (:userIds) group by t.fullyValidatedBy
        ''', [userIds: userIds]).collectEntries { [(it[0]): it[1]] }
        def lastActive = ViewedTask.executeQuery('''
            select v.userId, to_timestamp(max(v.lastView)/1000) from ViewedTask v
            where v.userId in (:userIds) group by v.userId
        ''', [userIds: userIds]).collectEntries { [(it[0]): it[1]] }
        def projects = Transcription.executeQuery('''
            select t.fullyTranscribedBy, count(distinct t.project.id) from Transcription t
            where t.fullyTranscribedBy in (:userIds) group by t.fullyTranscribedBy
        ''', [userIds: userIds]).collectEntries { [(it[0]): it[1]] }
        def roles = UserRole.executeQuery('''
            select distinct r.user.userId, r.role.name from UserRole r
            where r.user.userId in (:userIds)
        ''', [userIds: userIds]).groupBy { it[0] }.collectEntries { id, rows ->
            [(id): rows.collect { it[1] }]
        }
        [validated: validated, lastActive: lastActive, projects: projects, roles: roles]
    }

    @Transactional(readOnly = true)
    Map loadTranscribeTimes(List<String> userIds, Date startDate, Date endDate) {
        Transcription.executeQuery('''
            select t.fullyTranscribedBy, sum(t.timeToTranscribe) from Transcription t
            where t.fullyTranscribedBy in (:userIds)
                and t.dateFullyTranscribed >= :startDate and t.dateFullyTranscribed <= :endDate
            group by t.fullyTranscribedBy
        ''', [userIds: userIds, startDate: startDate, endDate: endDate])
                .collectEntries { [(it[0]): it[1]] }
    }

    @Transactional(readOnly = true)
    List loadTranscriptions(String userId, Date startDate, Date endDate, Long lastId) {
        Transcription.executeQuery('''
            select t.id, i.name, p.name, t.task.id, t.dateFullyTranscribed
            from Transcription t join t.project p left join p.institution i
            where t.fullyTranscribedBy = :userId and t.id > :lastId
                and t.dateFullyTranscribed >= :startDate and t.dateFullyTranscribed <= :endDate
            order by t.id
        ''', [userId: userId, startDate: startDate, endDate: endDate, lastId: lastId],
                [max: REPORT_BATCH_SIZE])
    }

    @NotTransactional
    def getUserDetails(List<String> userIds) {
        try {
            return authService.getUserDetailsById(userIds, true)
        } catch (Exception e) {
            log.warn("couldn't get user details from web service", e)
            return [:]
        }
    }
}
