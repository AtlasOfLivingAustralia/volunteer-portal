package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import org.grails.plugins.web.DefaultGrailsTagDateHelper
import org.grails.plugins.web.taglib.FormatTagLib
import spock.lang.Specification

class UserAdminListViewSpec extends Specification implements TagLibUnitTest<FormatTagLib> {

    void "last visit displays a date and time or stays blank when unknown"() {
        given:
        tagLib.grailsTagDateHelper = new DefaultGrailsTagDateHelper()
        def view = new File('grails-app/views/user/adminList.gsp').text
        def afterCreated = view.split('date="\\$\\{userInstance.created\\}"/></td>', 2)[1]
        def cell = afterCreated.substring(0, afterCreated.indexOf('</td>') + '</td>'.length())
        Date visit = new Date(1_700_000_000_000L)

        expect:
        applyTemplate(cell, [userInstance: [lastVisit: visit]]).contains(visit.format('yyyy-MM-dd HH:mm'))
        applyTemplate(cell, [userInstance: [lastVisit: null]]).trim() == '<td class="text-center text-nowrap"></td>'
        view.indexOf('property="lastVisit"') > view.indexOf('property="created"')
    }
}
