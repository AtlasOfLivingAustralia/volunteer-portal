package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import grails.testing.services.ServiceUnitTest
import spock.lang.Specification

class PicklistServiceSpec extends Specification implements ServiceUnitTest<PicklistService>, DataTest {

    def setup() {
        mockDomains(Picklist, PicklistItem)
    }

    void "finds distinct picklists for a collection code in field and classifier order"() {
        given:
        def country = new Picklist(name: 'country').save(failOnError: true)
        def classified = new Picklist(name: 'country', fieldTypeClassifier: 'survey').save(failOnError: true)
        def other = new Picklist(name: 'scientificName').save(failOnError: true)
        new PicklistItem(picklist: country, institutionCode: 'ABC', value: 'one').save(failOnError: true)
        new PicklistItem(picklist: country, institutionCode: 'ABC', value: 'two').save(failOnError: true)
        new PicklistItem(picklist: classified, institutionCode: 'ABC', value: 'three').save(failOnError: true)
        new PicklistItem(picklist: other, institutionCode: 'XYZ', value: 'four').save(failOnError: true)
        new PicklistItem(picklist: other, value: 'global').save(failOnError: true)

        expect:
        service.findPicklistsByInstitutionCode('ABC')*.uiLabel == ['country', 'country (survey)']
        service.findPicklistsByInstitutionCode('XYZ')*.uiLabel == ['scientificName']
        service.findPicklistsByInstitutionCode('empty') == []
        service.findPicklistsByInstitutionCode(null)*.uiLabel == ['scientificName']
    }

    void "picklist lookup matches the classifier and institution code"() {
        given:
        ['survey', null, 'other'].each { picklistClassifier ->
            def picklist = new Picklist(name: 'country', fieldTypeClassifier: picklistClassifier).save(failOnError: true)
            [null, 'ABC', 'XYZ'].each { code ->
                new PicklistItem(
                    picklist: picklist,
                    institutionCode: code,
                    value: "${picklistClassifier ?: 'default'}-${code ?: 'global'}"
                ).save(failOnError: true)
            }
        }
        def project = new Project(picklistInstitutionCode: institutionCode)

        when:
        def items = service.getPicklistItemsForProject(DarwinCoreField.country, project, classifier)

        then:
        items*.value == [expectedValue]

        where:
        classifier | institutionCode | expectedValue
        'survey'   | 'ABC'           | 'survey-ABC'
        'survey'   | null            | 'survey-global'
        null       | 'ABC'           | 'default-ABC'
        null       | null            | 'default-global'
        ''         | ''              | 'default-global'
    }

    void "lookup without a classifier retains the two argument API"() {
        given:
        def picklist = new Picklist(name: 'country').save(failOnError: true)
        new PicklistItem(picklist: picklist, value: 'Australia').save(failOnError: true)

        when:
        def items = service.getPicklistItemsForProject(DarwinCoreField.country, new Project())

        then:
        items*.value == ['Australia']
    }

    void "missing classified picklist does not use the unclassified picklist"() {
        given:
        def picklist = new Picklist(name: 'country').save(failOnError: true)
        new PicklistItem(picklist: picklist, value: 'Australia').save(failOnError: true)

        when:
        def items = service.getPicklistItemsForProject(DarwinCoreField.country, new Project(), 'missing')

        then:
        items == []
    }
}
