package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.web.controllers.ControllerUnitTest
import spock.lang.Specification

class AdminControllerSpec extends Specification implements ControllerUnitTest<AdminController>, DataTest {

    UserService userService = Mock()
    SettingsService settingsService = Stub()
    EventSourceService eventSourceService = Mock()
    ActivityMonitorService activityMonitorService = Mock()
    int idleThresholdMinutes = 15
    List<String> transcriberTokens = ['/transcribe/']
    List<String> adminTokens = ['/admin/']

    def setup() {
        mockDomains(UserActivity, User)
        controller.userService = userService
        controller.settingsService = settingsService
        controller.eventSourceService = eventSourceService
        controller.activityMonitorService = activityMonitorService

        userService.isAdmin() >> true
        settingsService.getSetting('task.background.save', 15) >> { idleThresholdMinutes }
        settingsService.getSetting('system.activity.transcriber.tokens', ['/transcribe/']) >> { transcriberTokens }
        settingsService.getSetting('system.activity.admin.tokens', ['/admin/']) >> { adminTokens }
    }

    void "manageUserRoles forwards a valid role level to the query"() {
        given:
        mockDomains(Institution, Project)
        params.roleLevel = level
        userService.getCurrentUser() >> new User(userId: 'admin')
        userService.isSiteAdmin() >> true

        when:
        controller.manageUserRoles()

        then:
        1 * userService.listUserRoles({ it.roleLevel == expectedLevel }) >> [userRoleList: [], totalCount: 0]
        view == '/admin/manageUserRoles'

        where:
        level         | expectedLevel
        'institution' | 'institution'
        'expedition'  | 'expedition'
        ''            | null
    }

    void "systemActivityData rejects non-admin users before reading activity data"() {
        when:
        controller.systemActivityData()

        then:
        1 * userService.isAdmin() >> false
        0 * eventSourceService._
        0 * activityMonitorService._
        response.status == 403
        response.text == ''
    }

    void "systemActivityData returns an empty summary when nobody is online"() {
        given:
        def rateOfChange = [total: [delta: null], active: [delta: null], windowMinutes: 15, samples: 1]

        when:
        controller.systemActivityData()

        then:
        1 * activityMonitorService.recordSnapshot(_ as Long, 0, 0)
        1 * activityMonitorService.getRateOfChange(_ as Long, 0, 0) >> rateOfChange
        0 * eventSourceService._
        response.status == 200
        response.contentType.startsWith('application/json')
        response.json.activities == []
        response.json.totalOnlineUsers == 0
        response.json.activeUsersCount == 0
        response.json.idleUsersCount == 0
        response.json.idleThresholdMinutes == 15
        response.json.totalOpenEventSourceRequests == 0
        response.json.totalTranscribersOnline == 0
        response.json.totalAdminsOnline == 0
        response.json.longestSession == null
        response.json.rateOfChange == rateOfChange
    }

    void "systemActivityData summarizes sessions and maps activity emails to event source user IDs"() {
        given:
        long now = System.currentTimeMillis()
        def transcriber = saveActivity('transcriber@example.test', '/transcribe/task/1', now, 1, 30)
        def admin = saveActivity('admin@example.test', '/admin/systemActivity', now, 20, 180)
        def other = saveActivity('other@example.test', '/project/index', now, 5, 10)
        new User(userId: 'transcriber-id', email: transcriber.userId, created: new Date(now)).save(failOnError: true)
        new User(userId: 'admin-id', email: admin.userId, created: new Date(now)).save(failOnError: true)
        def rateOfChange = [total: [delta: 2], active: [delta: 1], windowMinutes: 10, samples: 3]
        long snapshotTime

        when:
        controller.systemActivityData()

        then:
        1 * eventSourceService.getOpenRequestsForUser('transcriber-id') >> 2
        1 * eventSourceService.getOpenRequestsForUser('admin-id') >> 1
        1 * eventSourceService.getOpenRequestsForUser('') >> 0
        1 * activityMonitorService.recordSnapshot(_ as Long, 3, 2) >> { long timestamp, int total, int active ->
            snapshotTime = timestamp
        }
        1 * activityMonitorService.getRateOfChange(_ as Long, 3, 2) >> { long timestamp, int total, int active ->
            assert timestamp == snapshotTime
            rateOfChange
        }
        response.status == 200
        response.json.totalOnlineUsers == 3
        response.json.activeUsersCount == 2
        response.json.idleUsersCount == 1
        response.json.idleThresholdMinutes == 15
        response.json.totalOpenEventSourceRequests == 3
        response.json.totalTranscribersOnline == 1
        response.json.totalAdminsOnline == 1
        response.json.longestSession.id == admin.id
        response.json.rateOfChange == rateOfChange
        response.json.activities*.userId == [transcriber.userId, other.userId, admin.userId]

        and:
        def activities = response.json.activities.collectEntries { [(it.userId): it] }
        activities[transcriber.userId].openESRequests == 2
        !activities[transcriber.userId].isIdle
        activities[transcriber.userId].idleMinutes == 1
        activities[transcriber.userId].lastRequest == transcriber.lastRequest
        activities[transcriber.userId].ip == transcriber.ip
        activities[transcriber.userId].timeFirstActivity
        activities[transcriber.userId].timeLastActivity
        activities[admin.userId].openESRequests == 1
        activities[admin.userId].isIdle
        activities[admin.userId].idleMinutes == 20
        activities[other.userId].openESRequests == 0
        !activities[other.userId].isIdle
        activities[other.userId].idleMinutes == 5
    }

    void "systemActivityData uses configured idle thresholds and counts each matching session once"() {
        given:
        idleThresholdMinutes = 5
        transcriberTokens = ['/work/', '/work/transcribe']
        adminTokens = ['/manage/', '/manage/users']
        long now = System.currentTimeMillis()
        saveActivity('worker@example.test', '/work/transcribe/1', now, 1, 10)
        saveActivity('manager@example.test', '/manage/users', now, 10, 30)
        saveActivity('legacy@example.test', '/transcribe/task/1', now, 2, 15)

        when:
        controller.systemActivityData()

        then:
        3 * eventSourceService.getOpenRequestsForUser('') >> 0
        1 * activityMonitorService.recordSnapshot(_ as Long, 3, 2)
        1 * activityMonitorService.getRateOfChange(_ as Long, 3, 2) >> [:]
        response.json.idleThresholdMinutes == 5
        response.json.activeUsersCount == 2
        response.json.idleUsersCount == 1
        response.json.totalTranscribersOnline == 1
        response.json.totalAdminsOnline == 1
        response.json.activities.find { it.userId == 'manager@example.test' }.isIdle
    }

    private UserActivity saveActivity(String email, String path, long now, int lastActivityMinutesAgo, int firstActivityMinutesAgo) {
        new UserActivity(
                userId: email,
                lastRequest: path,
                ip: '192.0.2.1',
                timeLastActivity: new Date(now - lastActivityMinutesAgo * 60_000L),
                timeFirstActivity: new Date(now - firstActivityMinutesAgo * 60_000L)
        ).save(failOnError: true)
    }
}
