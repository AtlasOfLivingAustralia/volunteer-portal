# External transcription editors

The `externalTranscribe` template embeds an editor supplied by an approved external provider. DigiVol assigns tasks and records contributions; the provider saves the volunteer's work and retains the detailed results. DigiVol does not import those results or perform its separate validation workflow for these tasks.

## Provider configuration

Site operators configure named providers in the external DigiVol configuration, not in template parameters. Supply the `authorization` value from a deployment-managed secret and include the complete `Authorization` header value required by the provider. Do not commit credentials or put them in template parameters.

```yaml
externalEditors:
  providers:
    example:
      apiBaseUrl: https://provider.example/api/digivol/v1/
      authorization: "${EXTERNAL_EDITOR_AUTHORIZATION}"
      iframeOrigins:
        - https://editor.provider.example
```

The API base URL must be HTTPS, end in `/`, and have no query, fragment or user information. Iframe origins must be HTTPS origins without a path. DigiVol does not follow API redirects. Configure outbound networking so only trusted provider endpoints are reachable. Keep provider credentials and iframe URLs out of application, proxy, access and monitoring logs; iframe URLs are short-lived bearer credentials. Rotate the deployment secret when needed.

The provider must allow the DigiVol site origin in its `Content-Security-Policy: frame-ancestors` response directive. If DigiVol's deployment applies a `frame-src` policy, allow the configured editor origin there. Confirm that the provider is allowed to receive a stable DigiVol volunteer ID under the deployment's privacy arrangements.

## Provider API contract

The following server-to-server requests use JSON and the configured `Authorization` header. The task identifier is the URL-encoded `Task.externalIdentifier`, represented as one path segment; `volunteer_id` is the current signed-in DigiVol ID as a string.

```http
POST {apiBaseUrl}tasks/{externalIdentifier}/launch/
Content-Type: application/json

{"volunteer_id":"42"}
```

A successful launch responds with HTTP 200 and JSON such as:

```json
{"embed_url":"https://editor.provider.example/embed/short-lived-token","expires_in":7200}
```

The URL must match a configured iframe origin exactly. It must open an editor scoped to this task and volunteer without another login. A new launch must resume saved work.

```http
POST {apiBaseUrl}tasks/{externalIdentifier}/progress/
Content-Type: application/json

{"volunteer_id":"42"}
```

The response must be HTTP 200 and include a JSON boolean, for example `{"complete":true}`. Providers may include additional informational counts. `complete` must only be true when all required work for this task and volunteer is durably saved. It must remain true for retries after completion unless the work is deliberately reset. A timeout, non-200 response, malformed JSON or missing/non-boolean completion value prevents submission. DigiVol uses a ten-second connection and request timeout.

The provider is responsible for matching this contract, access control within the editor, isolation between volunteers, editor session expiry and persistence. The exact authorization scheme must be agreed with the provider; configure the full value rather than assuming a scheme.

## Expedition setup

1. A site operator configures and approves the provider, its credentials and embedding policy.
2. An authorised template editor creates an `externalTranscribe` template and selects the configured provider. A template can be shared by multiple expeditions; changing its provider affects all of them.
3. Assign the template to an expedition. On its task staging page, create an external task using the provider's task identifier. An image is not required.
4. A volunteer opens an assigned task, saves work in the external editor and uses DigiVol's submit button. DigiVol checks the provider's progress before recording a contribution. Reloading obtains a fresh editor URL and resumes saved work.

DigiVol's normal task locks and required transcription counts still apply; independently scoped provider progress does not override task allocation. Skipping or saving an unfinished DigiVol record does not submit external work. External tasks cannot be validated through DigiVol, and DigiVol exports do not contain the provider's detailed results.

## Staging checks

Using a provider that implements this contract, verify launch without a second login, save and resume, incomplete and completed submission, retry without duplicate contribution, provider outage, and volunteer isolation where the expedition's allocation permits another transcription. Check no-image task navigation, lock expiry, read-only views, embedding policies and log redaction before enabling the integration.
