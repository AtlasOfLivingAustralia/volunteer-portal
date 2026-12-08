package au.org.ala.volunteer

import grails.testing.gorm.DataTest
import spock.lang.Specification

class FrontPageServiceSpec extends Specification implements DataTest {

    FrontPageService service

    def setup() {
        mockDomain(FrontPage)
        service = new FrontPageService()
        service.sanitizerService = new SanitizerService()
    }

    void "initial system message is sanitized before delivery"() {
        given:
        new FrontPage(systemMessage: input).save(failOnError: true)
        Closure startMessage
        service.eventSourceService = Mock(EventSourceService) {
            1 * addEventSourceStartMessage(_) >> { Closure callback -> startMessage = callback }
        }

        when:
        service.init()
        def message = startMessage('user')[0]

        then:
        message.event == FrontPageService.ALERT_MESSAGE
        message.data == expected

        where:
        input                                             | expected
        '<b>Important</b><script>alert(1)</script>'       | '<b>Important</b>'
        '<a href="javascript:alert(1)">Unsafe</a>'         | 'Unsafe'
        'Plain text'                                      | 'Plain text'
        null                                              | ''
    }

    void "updated system message preserves safe HTML and removes unsafe content"() {
        given:
        def publishedEvent
        def publishedMessage
        service.metaClass.notify = { String event, Message.EventSourceMessage message ->
            publishedEvent = event
            publishedMessage = message
        }

        when:
        service.alertMessage('<b>Important</b><script>alert(1)</script>')

        then:
        publishedEvent == EventSourceService.NEW_MESSAGE
        publishedMessage.event == FrontPageService.ALERT_MESSAGE
        publishedMessage.data == '<b>Important</b>'
    }

}
