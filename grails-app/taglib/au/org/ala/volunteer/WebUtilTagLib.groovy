package au.org.ala.volunteer

import org.springframework.web.util.HtmlUtils

class WebUtilTagLib {

    static namespace = 'web'

    /**
     * Renders a badge with the appropriate styling based on the badge type.
     *
     * @attr badge Optional. A status, forum topic type or label colour. Also accepts success, warning and primary.
     * @attr default Optional. If true, renders a default badge style.
     * @attr class Optional. Additional CSS classes; explicit padding overrides the defaults. Badges always use rounded.
     * @attr element Optional. HTML element: span (default), div or button.
     * Other attributes (id, title, aria-*, data-*, etc.) are passed through to the element.
     * Without a type or CSS classes, a default badge is rendered (overriding default="false").
     * Nothing is rendered when the body is empty.
     */
    def badge = { attrs, body ->
        def badgeType = attrs.badge
        def defaultBadge = attrs.default?.toString()?.toBoolean() ?: false
        def customClasses = attrs.class?.toString() ?: ''

        def content = body()?.toString()
        if (!content?.trim()) {
            return
        }

        if (!badgeType && !customClasses) {
            defaultBadge = true
        }

        def element = attrs.element as String ?: 'span'
        if (!(element in ['span', 'div', 'button'])) {
            throw new IllegalArgumentException("Unsupported badge element: ${element}")
        }

        def badgeClasses = [
            'default': 'badge--neutral border border-secondary',
            'light'  : 'badge--light border border-secondary',
            'info'   : 'badge--lightblue border border-info',
            'success': 'badge--validated border border-validated',
            'warning': 'badge--inactive border border-warning-subtle',
            'inactive': 'badge--inactive border border-warning-subtle',
            'primary': 'badge--primary border border-primary',
            'keyword': 'badge-keyword border border-red',
            'project': 'badge-project border border-primary',
            'danger' : 'bg-danger border border-danger',
            'danger-subtle': 'bg-danger-subtle text-danger-emphasis border border-danger-subtle'
        ]
        def classes = ['badge']
        if (badgeType && !defaultBadge) {
            classes << (badgeClasses[badgeType] ?: "badge--${badgeType}")
        } else if (defaultBadge) {
            classes << 'badge--neutral border border-secondary'
        }
        customClasses = customClasses.split(/\s+/).findAll { !(it ==~ /rounded(?:-\S+)?/) }.join(' ')
        classes << 'rounded'

        if (customClasses) {
            classes << customClasses
        }

        out << "<${element} class=\"${HtmlUtils.htmlEscape(classes.join(' '))}\""
        attrs.findAll { key, value -> !(key in ['badge', 'default', 'class', 'element']) && value != null }.each { key, value ->
            out << " ${key}=\"${HtmlUtils.htmlEscape(value.toString())}\""
        }
        out << '>'
        out << content
        out << "</${element}>"
    }

    def requiredStar = { attrs, body ->
        out << '<span class="text-danger ms-1" title="Required field" aria-hidden="true">*</span>'
    }
}
