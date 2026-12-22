package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import spock.lang.Specification

class PicklistSettingsViewSpec extends Specification implements TagLibUnitTest<WebUtilTagLib> {

    void "renders the saved collection code and its picklists"() {
        given:
        def view = new File('grails-app/views/project/editPicklistSettings.gsp').text
        def template = '<section class="card shadow-sm">' +
                view.split('<section class="card shadow-sm">', 2)[1].split('</section>', 2)[0] +
                '</section>'
        def picklists = [
            new Picklist(name: 'country'),
            new Picklist(name: 'scientificName', fieldTypeClassifier: 'survey')
        ]

        when:
        def html = applyTemplate(template, [
            projectInstance: new Project(picklistInstitutionCode: 'ABC'),
            picklistInstitutionCodes: ['ABC'],
            savedCollectionCode: 'ABC',
            availablePicklists: picklists
        ])

        then:
        !html.contains('alert-warning')
        html.contains('<ul class="list-group">')
        !html.contains('alert-info')
        html.contains('Available picklists for ABC')
        (html =~ /<option value="">/).count == 1
        html.contains('- Select a Collection Code -')
        html.contains('<li class="list-group-item">country</li>')
        html.contains('<li class="list-group-item">scientificName (survey)</li>')
    }

    void "renders a warning without a saved collection and an empty state without picklists"() {
        given:
        def view = new File('grails-app/views/project/editPicklistSettings.gsp').text
        def template = '<section class="card shadow-sm">' +
                view.split('<section class="card shadow-sm">', 2)[1].split('</section>', 2)[0] +
                '</section>'

        when:
        def html = applyTemplate(template, [
            projectInstance: new Project(picklistInstitutionCode: code),
            picklistInstitutionCodes: ['ABC'],
            savedCollectionCode: code,
            availablePicklists: []
        ])

        then:
        html.contains('alert-warning') == !code
        html.contains('<ul class="list-group">') == !!code
        !html.contains('alert-info')
        html.contains('No picklists are available for this collection code.') == !!code

        where:
        code << [null, 'ABC']
    }
}
