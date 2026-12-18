package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import spock.lang.Specification

class AdminIndexViewSpec extends Specification implements TagLibUnitTest<VolunteerTagLib> {

    def setup() {
        tagLib.metaClass.getSitemesh = { ->
            [captureContent: { attrs, body ->
                request.setAttribute('capturedTag', attrs.tag)
                body()
            }]
        }
    }

    void "admin dashboard uses the admin layout and retains role-specific tools"() {
        given:
        tagLib.userService = Stub(UserService) {
            isSiteAdmin() >> siteAdmin
        }
        def template = new File('grails-app/views/admin/index.gsp').text
                .split('<asset:script>')[0] + '</body></html>'

        when:
        def html = applyTemplate(template, [onlineUserCount: 12])

        then:
        html.contains('name="layout" content="digivol-admin"')
        html.contains('name="admin-nav" content="home"')
        request.getAttribute('capturedTag') == 'admin-header'
        html.contains('Administration</h1>')
        html.contains('New Expedition')
        html.contains('Send Message')
        html.contains('id="adminToolFilter"')
        html.contains('id="adminPortalGrid"')
        html.contains('Apply for a new Institution') == !siteAdmin
        html.contains('Online Users') == siteAdmin
        html.contains('User Roles') == siteAdmin
        html.contains('Site Appearance &amp; News') == siteAdmin
        !html.contains('<main')
        !html.contains('<footer')

        where:
        siteAdmin << [true, false]
    }

    void "admin sidebar links to the same tools as the dashboard"() {
        given:
        tagLib.userService = Stub(UserService) {
            isSiteAdmin() >> siteAdmin
        }
        def layout = new File('grails-app/views/layouts/digivol-admin.gsp').text
        def sidebar = '<aside' + layout.split('<aside', 2)[1].split('</aside>', 2)[0] + '</aside>'

        when:
        def html = applyTemplate(sidebar)

        then:
        html.contains('href="/admin/institutions/index"')
        html.contains('href="/message/index"')
        html.contains('href="/admin/label/index"') == siteAdmin
        html.contains('href="/admin/achievements/index"') == siteAdmin
        html.contains('href="/admin/leaderboard/index"') == siteAdmin
        html.contains('href="/admin/landingPage/index"') == siteAdmin

        where:
        siteAdmin << [true, false]
    }

    void "admin layout renders flash messages before the header"() {
        given:
        flash.message = 'Dashboard updated'
        def layout = new File('grails-app/views/layouts/digivol-admin.gsp').text
        def main = layout.split('<main', 2)[1].split('</main>', 2)[0]

        when:
        def html = applyTemplate(main.split('<g:pageProperty', 2)[0])

        then:
        html.contains('Dashboard updated')
        main.indexOf('<cl:messages/>') < main.indexOf('<g:pageProperty name="page.admin-header"/>')
    }
}
