package au.org.ala.volunteer

import org.grails.config.PropertySourcesConfig
import org.springframework.boot.env.YamlPropertySourceLoader
import org.springframework.core.env.MutablePropertySources
import org.springframework.core.io.ByteArrayResource
import spock.lang.Specification

class ExternalEditorConfigurationSpec extends Specification {
    void 'provider profiles are read from external YAML configuration'() {
        given:
        def yaml = '''\
externalEditors:
  providers:
    demo:
      apiBaseUrl: https://api.example.org/api/digivol/v1/
      authorization: Bearer test
      iframeOrigins:
        - https://editor.example.org
'''
        def sources = new MutablePropertySources()
        new YamlPropertySourceLoader().load('test', new ByteArrayResource(yaml.bytes)).each { sources.addLast(it) }
        def service = new ExternalEditorService(grailsApplication: new Expando(config: new PropertySourcesConfig(sources)))

        expect:
        service.providers().demo.apiBaseUrl == 'https://api.example.org/api/digivol/v1/'
        service.providers().demo.iframeOrigins == ['https://editor.example.org']
    }
}
