package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import org.springframework.validation.BeanPropertyBindingResult
import org.springframework.validation.Errors
import spock.lang.Specification

class VolunteerTagLibSpec extends Specification implements TagLibUnitTest<VolunteerTagLib> {

    def setup() {
        mockTagLib(WebUtilTagLib)
        mockTagLib(AlertTagLib)
        tagLib.metaClass.getSitemesh = { ->
            [captureContent: { attrs, body ->
                request.setAttribute('capturedTag', attrs.tag)
                body()
            }]
        }
    }

    void "admin header captures breadcrumbs, title and body"() {
        when:
        def html = applyTemplate('''
            <cl:adminHeaderContent title="${title}" crumbLabel="Edit">
                <% pageScope.crumbs = [[link: '/settings?a=1&b=2', label: 'Settings & tools']] %>
                <a href="/action">Action</a>
            </cl:adminHeaderContent>
        ''', [title: 'Edit <setting>'])

        then:
        request.getAttribute('capturedTag') == 'admin-header'
        html.contains("<nav aria-label='breadcrumb'>")
        html.contains("<ol class='breadcrumb small mb-3'>")
        html.contains("href='/admin/index'")
        html.contains('Settings &amp; tools')
        html.contains('/settings?a=1&amp;b=2')
        html.contains("aria-current='page'>Edit</li>")
        html.contains('Edit &lt;setting&gt;')
        html.contains('<a href="/action">Action</a>')
    }

    void "admin header supports numbered breadcrumbs and hiding title and breadcrumbs"() {
        when:
        def html = applyTemplate('''
            <cl:adminHeaderContent title="Edit" breadcrumb1="${[link: '/settings', label: 'Settings']}"/>
        ''')
        def hidden = applyTemplate('''
            <cl:adminHeaderContent title="Edit" hideTitle="${true}" hideCrumbs="${true}"/>
        ''')

        then:
        html.contains("href='/settings'")
        html.contains('>Settings</a>')
        html.contains("aria-current='page'>Edit</li>")
        html.contains('>Edit</h1>')
        !hidden.contains('<nav')
        !hidden.contains('<h1')
    }

    void "spinner uses an animated decorative Bootstrap icon"() {
        when:
        def html = applyTemplate('<cl:spinner/>')

        then:
        html == '<i class="bi bi-gear-fill icon-spin icon-2x" aria-hidden="true"></i>'
    }

    /** Minimal stand-in for a domain object: the tag only ever reads `bean.errors`. */
    static class Thing {
        String name
        Errors errors
    }

    private static Thing thingWithErrors(Map<String, List<String>> messagesByField) {
        def thing = new Thing(name: 'value')
        def errors = new BeanPropertyBindingResult(thing, 'thing')
        messagesByField.each { field, messages ->
            messages.each { message ->
                errors.rejectValue(field, "thing.${field}.invalid", null, message)
            }
        }
        thing.errors = errors
        return thing
    }

    void "renders an invalid-feedback block containing the field's message"() {
        given:
        def thing = thingWithErrors(name: ['Name cannot be blank'])

        when:
        def html = applyTemplate('<cl:fieldError bean="${bean}" field="name"/>', [bean: thing])

        then:
        html == '<div class="invalid-feedback">Name cannot be blank</div>'
    }

    void "joins multiple errors on the same field"() {
        given:
        def thing = thingWithErrors(name: ['Name cannot be blank', 'Name must be unique'])

        when:
        def html = applyTemplate('<cl:fieldError bean="${bean}" field="name"/>', [bean: thing])

        then:
        html == '<div class="invalid-feedback">Name cannot be blank<br/>Name must be unique</div>'
    }

    void "renders nothing when the field has no errors"() {
        given:
        def thing = thingWithErrors(name: ['Name cannot be blank'])

        when: 'a different field is asked for'
        def html = applyTemplate('<cl:fieldError bean="${bean}" field="other"/>', [bean: thing])

        then:
        html == ''
    }

    void "renders nothing when the bean is null"() {
        when:
        def html = applyTemplate('<cl:fieldError bean="${bean}" field="name"/>', [bean: null])

        then:
        html == ''
    }

    void "renders nothing when no field is given"() {
        given:
        def thing = thingWithErrors(name: ['Name cannot be blank'])

        when:
        def html = applyTemplate('<cl:fieldError bean="${bean}"/>', [bean: thing])

        then:
        html == ''
    }

    void "escapes markup in the message"() {
        given:
        def thing = thingWithErrors(name: ['Must not contain <script>'])

        when:
        def html = applyTemplate('<cl:fieldError bean="${bean}" field="name"/>', [bean: thing])

        then:
        html == '<div class="invalid-feedback">Must not contain &lt;script&gt;</div>'
    }

    void "global error summary excludes field errors and escapes global messages"() {
        given:
        def thing = thingWithErrors(name: ['Field error'])
        thing.errors.reject('global.invalid', null, 'Global <error>')
        thing.errors.reject('global.second', null, 'Another error')

        when:
        def html = applyTemplate('<cl:globalErrors bean="${bean}"/><cl:fieldError bean="${bean}" field="name"/>', [bean: thing])

        then:
        html.contains('id="domain-alert-container" class="domain-alert"')
        html.contains('id="domain-alert" class="alert alert-danger alert-dismissible')
        html.contains('class="btn-close position-absolute top-0 end-0"')
        !html.contains('d-none')
        html.contains('>Global &lt;error&gt;</li>')
        html.contains('>Another error</li>')
        html.count('Field error') == 1
        html.contains('<div class="invalid-feedback">Field error</div>')
    }

    void "global error summary renders nothing for field-only errors or a null bean"() {
        expect:
        applyTemplate('<cl:globalErrors bean="${bean}"/>', [bean: bean]) == ''

        where:
        bean << [null, thingWithErrors([:]), thingWithErrors(name: ['Field error'])]
    }

    void "shared notification still renders attached errors and supports a hidden alert"() {
        given:
        def thing = thingWithErrors(name: ['Field error'])

        when:
        def html = applyTemplate(
                '<g:render template="/common/notificationAlert" model="${[attachedBean: bean, style: \'danger\', initiallyVisible: false]}"/>',
                [bean: thing])

        then:
        html.contains('alert-dismissible d-none')
        html.contains('class="btn-close position-absolute top-0 end-0"')
        html.contains('>Field error</li>')
    }

    void "validation status renders the shared badge and escapes the validator name"() {
        given:
        tagLib.userService = Stub(UserService) {
            detailsForUserId('validator') >> [displayName: '<Validator>']
        }
        def task = new Task(fullyValidatedBy: 'validator', isValid: true,
            dateFullyValidated: Date.parse('yyyy-MM-dd HH:mm:ss', '2026-11-23 12:00:00'))

        when:
        def html = applyTemplate('<cl:validationStatus task="${task}"/>', [task: task])

        then:
        html == '<span class="badge badge--validated rounded">Validated by &lt;Validator&gt; on 2026-11-23 12:00:00</span>'
    }
}
