package au.org.ala.volunteer

import org.grails.orm.hibernate.HibernateDatastore
import org.springframework.transaction.TransactionStatus
import org.springframework.transaction.interceptor.DefaultTransactionAttribute
import spock.lang.Shared
import spock.lang.Specification

class UserActivityPurgeSpec extends Specification {

    @Shared HibernateDatastore datastore
    TransactionStatus transaction
    UserService service

    def setupSpec() {
        datastore = new HibernateDatastore([
                'dataSource.url': 'jdbc:h2:mem:user_activity_purge;MODE=PostgreSQL;DB_CLOSE_DELAY=-1',
                'dataSource.driverClassName': 'org.h2.Driver',
                'dataSource.username': 'sa',
                'dataSource.password': '',
                'dataSource.dbCreate': 'create-drop',
                'hibernate.dialect': 'net.kaleidos.hibernate.PostgresqlExtensionsDialect',
                'hibernate.cache.use_second_level_cache': false
        ], User, UserActivity)
    }

    def cleanupSpec() {
        datastore?.destroy()
    }

    def setup() {
        transaction = datastore.transactionManager.getTransaction(new DefaultTransactionAttribute())
        service = new UserService()
        service.grailsApplication = [config: new Expando(getProperty: { String key, Class type, defaultValue -> true })]
    }

    def cleanup() {
        datastore.transactionManager.rollback(transaction)
    }

    def "purge records the latest expired activity without moving last visit backwards"() {
        given:
        Date now = new Date()
        Date older = new Date(now.time - 180_000)
        Date latest = new Date(now.time - 120_000)
        Date recent = new Date(now.time - 10_000)
        user('first', older)
        user('second', recent)
        user('third', null)
        user('fourth', null)
        activity('first', latest)
        activity('first', older)
        activity('second', older)
        activity('third', older)
        activity('missing', older)
        activity('fourth', recent)
        datastore.sessionFactory.currentSession.flush()

        when:
        service.purgeUserActivity(60)
        datastore.sessionFactory.currentSession.flush()
        datastore.sessionFactory.currentSession.clear()

        then:
        User.findByUserId('first').lastVisit.time == latest.time
        User.findByUserId('second').lastVisit.time == recent.time
        User.findByUserId('third').lastVisit.time == older.time
        User.findByUserId('fourth').lastVisit == null
        UserActivity.list()*.userId == ['fourth']
    }

    def "purge does nothing when activity monitoring is disabled"() {
        given:
        service.grailsApplication.config.getProperty = { String key, Class type, defaultValue -> false }
        Date old = new Date(System.currentTimeMillis() - 120_000)
        user('first', null)
        activity('first', old)
        datastore.sessionFactory.currentSession.flush()

        when:
        service.purgeUserActivity(60)

        then:
        User.findByUserId('first').lastVisit == null
        UserActivity.count() == 1
    }

    private static User user(String userId, Date lastVisit) {
        new User(userId: userId, email: "${userId}@example.org", created: new Date(),
                lastVisit: lastVisit).save(failOnError: true)
    }

    private static UserActivity activity(String userId, Date time) {
        new UserActivity(userId: userId, lastRequest: '/test',
                timeFirstActivity: time, timeLastActivity: time).save(failOnError: true)
    }
}
