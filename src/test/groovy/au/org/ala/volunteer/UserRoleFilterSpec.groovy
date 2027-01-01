package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import groovy.sql.Sql
import org.springframework.jdbc.datasource.DriverManagerDataSource
import spock.lang.Specification
import spock.lang.Unroll

class UserRoleFilterSpec extends Specification implements DataTest {

    @Unroll
    void "role level #level filters both results and count"() {
        given:
        mockDomain(UserRole)
        def institutionRole = new UserRole().save(validate: false)
        def expeditionRole = new UserRole().save(validate: false)
        def secondExpeditionRole = new UserRole().save(validate: false)
        def dataSource = new DriverManagerDataSource(
                "jdbc:h2:mem:roles_${UUID.randomUUID().toString().replace('-', '')};MODE=PostgreSQL;DB_CLOSE_DELAY=-1", 'sa', '')
        dataSource.setDriverClassName('org.h2.Driver')
        def sql = new Sql(dataSource)
        sql.execute('create table role (id bigint, name varchar(100))')
        sql.execute('create table vp_user (id bigint, last_name varchar(100))')
        sql.execute('create table institution (id bigint, name varchar(100))')
        sql.execute('create table project (id bigint, institution_id bigint, name varchar(100))')
        sql.execute('create table user_role (id bigint, project_id bigint, institution_id bigint, user_id bigint, role_id bigint)')
        sql.execute('insert into role values (1, ?)', [BVPRole.VALIDATOR])
        sql.execute("insert into vp_user values (1, 'Smith')")
        sql.execute("insert into institution values (1, 'First'), (2, 'Second')")
        sql.execute("insert into project values (1, 1, 'One'), (2, 2, 'Two')")
        sql.execute("insert into user_role values (${institutionRole.id}, null, 1, 1, 1)")
        sql.execute("insert into user_role values (${expeditionRole.id}, 1, null, 1, 1)")
        sql.execute("insert into user_role values (${secondExpeditionRole.id}, 2, null, 1, 1)")
        sql.close()
        def service = Spy(UserService) {
            isInstitutionAdmin() >> true
        }
        service.dataSource = dataSource

        when:
        def result = service.listUserRoles([roleLevel: level, institution: 1L, max: 1, offset: offset])

        then:
        result.totalCount == count
        result.userRoleList*.id == expectedIds.collect { [institutionRole.id, expeditionRole.id][it] }

        cleanup:
        def cleanupSql = new Sql(dataSource)
        cleanupSql.execute('set db_close_delay 0')
        cleanupSql.close()

        where:
        level         | offset | count | expectedIds
        ''            | 2      | 2     | []
        'institution' | 0      | 1     | [0]
        'expedition'  | 0      | 1     | [1]
        'expedition'  | 1      | 1     | []
    }
}
