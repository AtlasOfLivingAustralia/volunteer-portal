package au.org.ala.volunteer

import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import spock.lang.Specification
import spock.lang.Unroll

class ExternalEditorServiceSpec extends Specification {

    ExternalEditorService service
    HttpClient client
    HttpResponse response

    void setup() {
        client = Mock(HttpClient)
        response = Stub(HttpResponse)
        service = new ExternalEditorService(client: client)
        service.metaClass.providers = {
            [demo: [apiBaseUrl: 'https://api.example.org/api/digivol/v1/',
                    authorization: 'Bearer test', iframeOrigins: ['https://editor.example.org']]]
        }
    }

    void 'launch encodes the task identifier and validates the editor origin'() {
        given:
        response.statusCode() >> 200
        response.body() >> '{"embed_url":"https://editor.example.org/embed/token","expires_in":7200}'

        when:
        String url = service.launch('demo', 'a/b c', '42')

        then:
        1 * client.send({ HttpRequest request ->
            assert request.uri().toString() == 'https://api.example.org/api/digivol/v1/tasks/a%2Fb%20c/launch/'
            assert request.headers().firstValue('Authorization').get() == 'Bearer test'
            true
        }, _) >> response
        url == 'https://editor.example.org/embed/token'
    }

    @Unroll
    void 'invalid launch response is rejected: #body'() {
        given:
        response.statusCode() >> 200
        response.body() >> body
        client.send(_, _) >> response

        when:
        service.launch('demo', 'task', '42')

        then:
        thrown(ExternalEditorException)

        where:
        body << [
                '{"embed_url":"https://attacker.example.org/embed","expires_in":100}',
                '{"embed_url":"http://editor.example.org/embed","expires_in":100}',
                '{"embed_url":"https://editor.example.org/embed","expires_in":0}',
                '{"embed_url":"https://editor.example.org/embed"}',
                '[]'
        ]
    }

    @Unroll
    void 'progress requires a boolean complete value: #body'() {
        given:
        response.statusCode() >> 200
        response.body() >> body
        client.send(_, _) >> response

        when:
        def result = service.complete('demo', 'task', '42')

        then:
        result == expected

        where:
        body                 | expected
        '{"complete":true}'  | true
        '{"complete":false}' | false
    }

    @Unroll
    void 'invalid progress does not report completion: #body'() {
        given:
        response.statusCode() >> 200
        response.body() >> body
        client.send(_, _) >> response

        when:
        service.complete('demo', 'task', '42')

        then:
        thrown(ExternalEditorException)

        where:
        body << ['{"complete":"true"}', '{}', 'not json', '']
    }

    void 'provider HTTP failures do not report completion'() {
        given:
        response.statusCode() >> 500
        client.send(_, _) >> response

        when:
        service.complete('demo', 'task', '42')

        then:
        thrown(ExternalEditorException)
    }
}
