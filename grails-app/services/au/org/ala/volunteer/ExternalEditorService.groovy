package au.org.ala.volunteer

import groovy.json.JsonOutput
import groovy.json.JsonSlurper

import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.nio.charset.StandardCharsets
import java.time.Duration

class ExternalEditorService {

    static final String VIEW_NAME = 'externalTranscribe'

    def grailsApplication

    HttpClient client = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .followRedirects(HttpClient.Redirect.NEVER)
            .build()

    boolean isExternal(Template template) {
        template?.viewName == VIEW_NAME
    }

    Map providers() {
        grailsApplication.config.getProperty('externalEditors.providers', Map, [:]) ?: [:]
    }

    boolean isConfigured(String providerId) {
        providerId && providers().containsKey(providerId)
    }

    String launch(String providerId, String taskId, String volunteerId) {
        Map provider = provider(providerId)
        Map result = request(provider, taskId, volunteerId, 'launch')
        if (!(result.embed_url instanceof String) || !(result.expires_in instanceof Number) ||
                result.expires_in <= 0) {
            throw new ExternalEditorException('Invalid launch response')
        }
        URI iframe = parseHttpsUri(result.embed_url as String)
        List origins = provider.iframeOrigins instanceof Collection ? provider.iframeOrigins as List : []
        if (!origins.any { originMatches(iframe, it as String) }) {
            throw new ExternalEditorException('Unapproved editor origin')
        }
        result.embed_url as String
    }

    boolean complete(String providerId, String taskId, String volunteerId) {
        Map result = request(provider(providerId), taskId, volunteerId, 'progress')
        if (!(result.complete instanceof Boolean)) {
            throw new ExternalEditorException('Invalid progress response')
        }
        result.complete as boolean
    }

    private Map provider(String providerId) {
        def provider = providers()[providerId]
        if (!(provider instanceof Map) || !provider.apiBaseUrl || !provider.authorization ||
                !(provider.iframeOrigins instanceof Collection) || !provider.iframeOrigins) {
            throw new ExternalEditorException('External editor is not configured')
        }
        provider as Map
    }

    private Map request(Map provider, String taskId, String volunteerId, String action) {
        if (!taskId || taskId in ['.', '..'] || !volunteerId) {
            throw new ExternalEditorException('Missing task or volunteer identifier')
        }
        URI base = parseHttpsUri(provider.apiBaseUrl as String)
        if (base.query || base.fragment || !base.path.endsWith('/')) {
            throw new ExternalEditorException('Invalid external editor API base URL')
        }
        String encodedId = URLEncoder.encode(taskId, StandardCharsets.UTF_8.name()).replace('+', '%20')
        URI endpoint = base.resolve("tasks/${encodedId}/${action}/")
        HttpRequest request
        try {
            request = HttpRequest.newBuilder(endpoint)
                    .timeout(Duration.ofSeconds(10))
                    .header('Authorization', provider.authorization as String)
                    .header('Content-Type', 'application/json')
                    .POST(HttpRequest.BodyPublishers.ofString(JsonOutput.toJson([volunteer_id: volunteerId])))
                    .build()
        } catch (IllegalArgumentException e) {
            throw new ExternalEditorException('Invalid external editor configuration')
        }
        try {
            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString())
            if (response.statusCode() != 200) {
                throw new ExternalEditorException("External editor returned HTTP ${response.statusCode()}")
            }
            if (!response.body()?.trim()) {
                throw new ExternalEditorException('Invalid external editor response')
            }
            def result = new JsonSlurper().parseText(response.body())
            if (!(result instanceof Map)) {
                throw new ExternalEditorException('Invalid external editor response')
            }
            return result as Map
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt()
            throw new ExternalEditorException('External editor request interrupted')
        } catch (IOException | groovy.json.JsonException e) {
            throw new ExternalEditorException('External editor request failed')
        }
    }

    private static URI parseHttpsUri(String value) {
        try {
            URI uri = new URI(value)
            if (uri.scheme != 'https' || !uri.host || uri.userInfo) {
                throw new ExternalEditorException('Invalid HTTPS URL')
            }
            return uri
        } catch (URISyntaxException e) {
            throw new ExternalEditorException('Invalid HTTPS URL')
        }
    }

    private static boolean originMatches(URI uri, String origin) {
        URI allowed = parseHttpsUri(origin)
        if ((allowed.path && allowed.path != '/') || allowed.query || allowed.fragment) {
            throw new ExternalEditorException('Invalid configured iframe origin')
        }
        uri.host.equalsIgnoreCase(allowed.host) &&
                (uri.port == -1 ? 443 : uri.port) == (allowed.port == -1 ? 443 : allowed.port)
    }
}
