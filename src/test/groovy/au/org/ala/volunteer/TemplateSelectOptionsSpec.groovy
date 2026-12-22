package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import groovy.util.XmlSlurper
import spock.lang.Specification

class TemplateSelectOptionsSpec extends Specification implements TagLibUnitTest<VolunteerTagLib> {

    void "renders grouped options with escaped labels and view names"() {
        given:
        tagLib.userService = Stub(UserService) {
            isSiteAdmin() >> false
        }
        def global = new Template(name: 'Bird <&>', viewName: "view'\"<&", isGlobal: true, projects: [])
        def current = new Template(name: 'Current', viewName: null, isHidden: true)
        def hidden = new Template(name: 'Hidden', viewName: 'hidden', isHidden: true)
        global.id = 1L
        current.id = 2L
        hidden.id = 3L
        def templates = [
            [category: 'c1', template: global],
            [category: 'c3', template: current],
            [category: 'c3', template: hidden]
        ]

        when:
        def html = applyTemplate('<cl:templateSelectOptions currentTemplateId="${currentId}" templateList="${templates}"/>',
                [currentId: 2L, templates: templates])
        def select = new XmlSlurper().parseText("<select>${html}</select>")
        then:
        select.optgroup*.@label*.text() == ['Global Templates', 'Available Templates']
        select.optgroup.option.size() == 2
        select.optgroup[0].option.text() == 'Bird <&>'
        select.optgroup[0].option.@'data-status'.text() == 'Global, Unassigned'
        select.optgroup[0].option.@'data-selection-order'.text() == '1'
        select.optgroup[0].option.@'data-view-name'.text() == "view'\"<&"
        select.optgroup[1].option.text() == 'Current'
        select.optgroup[1].option.@'data-status'.text() == 'Current, Hidden'
        select.optgroup[1].option.@'data-selection-order'.text() == '0'
        select.optgroup[1].option.@selected.text() == 'selected'
        select.optgroup[1].option.@'data-view-name'.text() == ''
        !html.contains('Bird <&>')
    }

    void "site administrators can select other hidden templates"() {
        given:
        tagLib.userService = Stub(UserService) {
            isSiteAdmin() >> true
        }
        def hidden = new Template(name: 'Hidden', viewName: 'secret', isHidden: true)
        hidden.id = 3L
        def templates = [[category: 'c2', template: hidden]]

        when:
        def html = applyTemplate('<cl:templateSelectOptions currentTemplateId="${currentId}" templateList="${templates}"/>',
                [currentId: 2L, templates: templates])
        def select = new XmlSlurper().parseText("<select>${html}</select>")

        then:
        select.optgroup.@label.text() == 'Hidden Templates'
        select.optgroup.option.@value.text() == '3'
        select.optgroup.option.@selected.text() == ''
        select.optgroup.option.text() == 'Hidden'
        select.optgroup.option.@'data-status'.text() == 'Hidden'
    }
}
