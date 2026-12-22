package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import spock.lang.Specification

class ProjectManageViewSpec extends Specification implements TagLibUnitTest<VolunteerTagLib> {

    def setup() {
        mockTagLib(WebUtilTagLib)
        mockTagLib(PaginationTagLib)
        tagLib.metaClass.getSitemesh = { ->
            [captureContent: { attrs, body ->
                request.setAttribute('capturedTag', attrs.tag)
                body()
            }]
        }
    }

    void "expedition management uses the admin layout for both administrator roles"() {
        given:
        tagLib.userService = Stub(UserService) {
            isSiteAdmin() >> siteAdmin
            isInstitutionAdmin() >> !siteAdmin
        }
        def template = new File('grails-app/views/project/manage.gsp').text
        def content = template.split('<asset:script', 2)[0] + '</body></html>'

        when:
        def html = applyTemplate(content, [
                imageStoreStats: [total: 100, free: 50, usable: 50],
                institutionList: [],
                statusFilterList: [],
                archiveProjectInstanceList: [],
                archiveProjectInstanceListSize: 0
        ])

        then:
        html.contains('name="layout" content="digivol-admin"')
        html.contains('name="admin-nav" content="expeditions"')
        request.getAttribute('capturedTag') == 'admin-header'
        html.contains('>Manage Expeditions</h1>')
        html.contains("aria-current='page'>Manage Expeditions</li>")
        html.count('>Admin</a>') == 1
        html.contains('New Expedition')
        html.contains('About this page')
        html.contains('aria-label="Disk usage"') == siteAdmin
        html.contains('name="institutionFilter"')
        html.contains('name="statusFilter"')
        html.contains("id='searchbox'")
        html.contains('<table')
        !html.contains('role="main"')
        template.contains('<asset:script type="text/javascript">')
        template.contains('$(".toggle-project-status").click')

        where:
        siteAdmin << [true, false]
    }

    void "action tooltips use the viewport and remain available for disabled actions"() {
        given:
        def template = new File('grails-app/views/project/manage.gsp').text
        def styles = new File('grails-app/assets/scss/modules/_components.scss').text

        expect:
        template.contains("customClass: 'project-manage-tooltip'")
        template.contains('popperConfig: config => ({')
        template.contains("name: 'computeStyles', options: { adaptive: false }")
        styles.contains('.project-manage-tooltip {\n\tpointer-events: none;')
        (template =~ /<span class="btn-group[^"]*" tabindex="0" role="button" aria-disabled="true"[^>]*data-bs-toggle="tooltip"/).count == 3
    }

    void "expedition and institution names are constrained and truncatable"() {
        given:
        def template = new File('grails-app/views/project/manage.gsp').text

        expect:
        template.contains('min-width: 1100px; table-layout: fixed;')
        template.contains('<th scope="col" style="width: 33%;">')
        template.contains('class="d-block fw-semibold text-truncate text-decoration-none"')
        template.contains('class="d-flex fs-8 text-body-secondary text-nowrap tnum mt-1"')
        template.contains('class="fw-mono text-truncate" style="min-width: 0;" title="${projectInstance.project.institution.name}"')
    }
}
