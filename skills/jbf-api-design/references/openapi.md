# The OpenAPI document

## Which version

Write the version the project's tools support. OpenAPI 3.1 is aligned with JSON Schema 2020-12; FastAPI and ASP.NET Core 10 emit it by default, while some Node generators still default to 3.0 (`@fastify/swagger` to 3.0.3, the `@hono/zod-openapi` examples to 3.0.0), so set the version on purpose. 3.2 adds a `query` method, nested tags, a `querystring` parameter defined by one schema, and item schemas for streamed responses (`text/event-stream`, `application/jsonl`); adopt it only once the project's generator, linter, diff tool and client generator all read it. 3.0 is still common in older projects: there, `nullable: true` replaces `type: [string, "null"]`, and `example` replaces `examples` in schemas.

## Spec first or code first

- **Spec first:** the YAML is written by hand and is the source. Code is written to match (or generated from it), and a contract test proves the running service matches. Best when clients and server are built in parallel or by different teams.
- **Code first:** the framework generates the spec from routes, models and annotations (FastAPI, ASP.NET Core with `Microsoft.AspNetCore.OpenApi`, `@fastify/swagger`, `@hono/zod-openapi`, `@nestjs/swagger`). The models are the source. **Commit the generated file** and regenerate it in CI, failing when it differs, so every contract change shows up in review and can be diffed.

Either way there is exactly one source; a hand-edited copy of a generated spec drifts within a week.

## Structure

```yaml
openapi: 3.1.0
info:
  title: Orders API
  version: 1.4.0          # the API's version, not the OpenAPI version
servers:
  - url: https://api.example.com/v1
paths:
  /orders:
    get:
      operationId: listOrders
      summary: List orders
      tags: [orders]
      parameters:
        - $ref: '#/components/parameters/Cursor'
        - $ref: '#/components/parameters/Limit'
      responses:
        '200':
          description: A page of orders
          content:
            application/json:
              schema: { $ref: '#/components/schemas/OrderPage' }
        '401': { $ref: '#/components/responses/Unauthorized' }
components:
  schemas: { … }
  parameters: { … }
  responses: { … }
  securitySchemes:
    bearerAuth: { type: http, scheme: bearer, bearerFormat: JWT }
security:
  - bearerAuth: []
```

- **`operationId`** on every operation, unique and stable: client generators turn it into method names, so renaming it is a breaking change for generated clients.
- **Reuse through `$ref`:** schemas, shared parameters (pagination, IDs) and shared responses (the Problem Details errors) live in `components` and are referenced, never copied.
- **Every operation lists its errors:** at least the auth errors, validation (`400`/`422`) where it takes input, `404` where it takes an ID, `409` where state can conflict, `429` where limits apply. A `default` response pointing at the Problem Details schema catches the rest.
- **Separate request and response schemas** when they differ (`OrderCreate` without `id` and timestamps; `Order` with them), or use `readOnly: true` on server-set fields. Don't make clients guess which fields they may send.
- **`required` and `additionalProperties`** set on purpose in every object schema; for request bodies, `additionalProperties: false` if the API rejects unknown fields.
- **Formats and constraints:** `format: date-time`, `format: uuid`, `minLength`, `maximum`, `pattern`, `enum`. These become validation in generated servers and docs for client developers.
- **Examples** on request bodies and responses, with realistic values (`ord_8f4a…`, not `string`). In 3.1, use `examples` (a list) in schemas and the named `examples` map on media types.
- **Descriptions** say what isn't obvious from the name: units, defaults, side effects, which errors mean what. Skip descriptions that restate the field name.
- `servers` with variables for environments, rather than hard-coded hosts in paths.

## Tooling

Use what the project has. Common choices, checked against their docs on 2026-12-22:

- **Spectral** (`@stoplight/spectral-cli`): `spectral lint openapi.yaml`, with rules in `.spectral.yaml` starting from `extends: ["spectral:oas"]`. Reads 2.0 through 3.2. Custom rules enforce the project's conventions (casing, required `operationId`, error responses).
- **Redocly CLI** (`@redocly/cli`): `redocly lint openapi.yaml`, configured by `redocly.yaml` in the project root; also bundles multi-file specs and builds docs.
- **oasdiff:** `oasdiff breaking base.yaml revision.yaml --fail-on ERR` lists breaking changes between two versions and exits non-zero on any error-level one; `oasdiff changelog` lists all changes. Its 3.2 support is still partial.

To get the deployed version for a diff: the spec file at the tag of the deployed release (`git show <tag>:<spec-path> > /tmp/base.yaml`), or for code first, check out the tag and regenerate.
