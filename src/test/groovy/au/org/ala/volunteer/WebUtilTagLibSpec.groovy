package au.org.ala.volunteer

import grails.testing.web.taglib.TagLibUnitTest
import spock.lang.Specification
import spock.lang.Unroll

class WebUtilTagLibSpec extends Specification implements TagLibUnitTest<WebUtilTagLib> {

    @Unroll
    void "renders the #type badge"() {
        when:
        def html = applyTemplate('<web:badge badge="${type}">Status</web:badge>', [type: type])

        then:
        html == "<span class=\"badge ${modifier} rounded\">Status</span>"

        where:
        type           | modifier
        'success'      | 'badge--validated border border-validated'
        'warning'      | 'badge--inactive border border-warning-subtle'
        'primary'      | 'badge--primary border border-primary'
        'archived'     | 'badge--archived'
        'answered'     | 'badge--answered'
        'green'        | 'badge--green'
        'keyword'      | 'badge-keyword border border-red'
        'project'      | 'badge-project border border-primary'
        '{{status}}'   | 'badge--{{status}}'
    }

    void "renders a neutral default badge"() {
        expect:
        applyTemplate('<web:badge default="true">Default</web:badge>') ==
            '<span class="badge badge--neutral border border-secondary rounded">Default</span>'
    }

    @Unroll
    void "renders a default badge when no badge is requested by #attributes"() {
        expect:
        applyTemplate("<web:badge ${attributes}><strong>Content</strong></web:badge>") == '<span class="badge badge--neutral border border-secondary rounded"><strong>Content</strong></span>'

        where:
        attributes << ['', 'badge="default"', 'default="false"']
    }

    void "preserves custom styling, attributes and body markup"() {
        when:
        def html = applyTemplate('''<web:badge class="bg-dark px-3 py-2" id="imageBadge"
            title="${title}" aria-label="Image" data-image-id="123"><i class="bi bi-image" aria-hidden="true"></i> Image</web:badge>''',
            [title: 'A "quote" & <image>'])

        then:
        html == '<span class="badge rounded bg-dark px-3 py-2" id="imageBadge" title="A &quot;quote&quot; &amp; &lt;image&gt;" aria-label="Image" data-image-id="123"><i class="bi bi-image" aria-hidden="true"></i> Image</span>'
    }

    void "escapes dynamic class values and body expressions"() {
        when:
        def html = applyTemplate('<web:badge badge="${type}">${content}</web:badge>',
            [type: 'red" onclick="alert(1)', content: '<script>alert(1)</script>'])

        then:
        html == '<span class="badge badge--red&quot; onclick=&quot;alert(1) rounded">&lt;script&gt;alert(1)&lt;/script&gt;</span>'
    }

    @Unroll
    void "renders a badge using the #element element"() {
        expect:
        applyTemplate('<web:badge badge="neutral" element="${element}">Label</web:badge>', [element: element]) ==
            "<${element} class=\"badge badge--neutral rounded\">Label</${element}>"

        where:
        element << ['span', 'div', 'button']
    }

    void "rejects unsupported elements"() {
        when:
        tagLib.badge.call([badge: 'neutral', element: 'script'], { 'Label' })

        then:
        thrown(IllegalArgumentException)
    }

    @Unroll
    void "renders nothing when the body is empty: #template"() {
        expect:
        applyTemplate(template) == ''

        where:
        template << ['<web:badge badge="base" class="p-0"/>', '<web:badge badge="success">   </web:badge>']
    }

    @Unroll
    void "standardises #rounding to a single rounded class"() {
        expect:
        applyTemplate('<web:badge class="${rounding} bg-primary">Label</web:badge>', [rounding: rounding]) ==
            '<span class="badge rounded bg-primary">Label</span>'

        where:
        rounding << ['rounded-pill', 'rounded-1', 'rounded-0', 'rounded', 'rounded rounded-pill']
    }
}
