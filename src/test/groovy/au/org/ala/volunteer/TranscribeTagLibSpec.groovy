package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import spock.lang.Specification

class TranscribeTagLibSpec extends Specification implements TagLibUnitTest<TranscribeTagLib> {

    private static Template templateWithViewParams() {
        new Template(viewParams: [:])
    }

    void "checkbox widget keeps cssClass for mandatory fields"() {
        given:
        def field = new TemplateField(
            fieldType: DarwinCoreField.country,
            type: FieldType.checkbox,
            mandatory: true,
            template: templateWithViewParams()
        )

        when:
        def html = applyTemplate('<g:renderWidgetHtml taskInstance="${task}" field="${field}" recordValues="${[:]}" recordIdx="0"/>', [
            task : new Task(project: new Project()),
            field: field
        ])

        then:
        html.contains('class="country validate[required] form-check-input mt-2"')
    }

    void "radio widget keeps cssClass for mandatory fields"() {
        given:
        tagLib.picklistService = Stub(PicklistService) {
            getPicklistItemsForProject(_, _, _) >> [[value: 'A'], [value: 'B']]
        }

        def field = new TemplateField(
            fieldType: DarwinCoreField.country,
            type: FieldType.radio,
            mandatory: true,
            template: templateWithViewParams()
        )

        when:
        def html = applyTemplate('<g:renderWidgetHtml taskInstance="${task}" field="${field}" recordValues="${[:]}" recordIdx="0"/>', [
            task : new Task(project: new Project()),
            field: field
        ])

        then:
        html.contains('class="country validate[required] form-check-input"')
        html.contains('<div class="form-check"><label class="form-check-label">')
    }

    void "select and radio widgets pass the template field classifier to the picklist service"() {
        given:
        tagLib.picklistService = Mock(PicklistService)
        def project = new Project()
        def field = new TemplateField(
            fieldType: DarwinCoreField.country,
            fieldTypeClassifier: 'survey',
            type: widgetType,
            template: templateWithViewParams()
        )

        when:
        def html = applyTemplate('<g:renderWidgetHtml taskInstance="${task}" field="${field}" recordValues="${[:]}" recordIdx="0"/>', [
            task : new Task(project: project),
            field: field
        ])

        then:
        1 * tagLib.picklistService.getPicklistItemsForProject(DarwinCoreField.country, project, 'survey') >> [[value: 'A']]
        html.contains('A')

        where:
        widgetType << [FieldType.select, FieldType.radio]
    }

    void "range widget uses classified measurement units and retains default units when empty"() {
        given:
        tagLib.picklistService = Mock(PicklistService)
        applicationContext.beanFactory.registerSingleton('picklistService', tagLib.picklistService)
        def project = new Project()
        def field = new TemplateField(
            fieldType: DarwinCoreField.measurementValue,
            fieldTypeClassifier: 'survey',
            type: FieldType.unitRange,
            template: templateWithViewParams()
        )

        when:
        def html = applyTemplate('<g:renderWidgetHtml taskInstance="${task}" field="${field}" recordValues="${[:]}" recordIdx="0"/>', [
            task : new Task(project: project),
            field: field
        ])

        then:
        1 * tagLib.picklistService.getPicklistItemsForProject(DarwinCoreField.measurementUnit, project, 'survey') >> items
        html.contains(expectedOption)

        cleanup:
        applicationContext.beanFactory.destroySingleton('picklistService')

        where:
        items                 | expectedOption
        [[value: 'Custom']]    | '>Custom</option>'
        []                    | '>Metres</option>'
    }
}
