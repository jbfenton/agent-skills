# Design: API and service skills

Status: built in `skills/jbf-api-design/`, `skills/jbf-api-service/` and `skills/jbf-api-mcp/` (2026-12-22). Checked against the official docs that day: OpenAPI 3.2.1 (3.1 still the common generated version), RFC 9457, RFC 9745 and RFC 8594, the RateLimit and Idempotency-Key fields still IETF drafts; Express 5, Fastify 5, Hono 5, NestJS 12, Next.js route handlers, Node 26 LTS, Zod 4; FastAPI 0.168 with Pydantic v2 only; .NET 10 LTS and 11 STS; MCP spec 2026-07-28 (stateless, no initialize handshake), TypeScript SDK v2, Python SDK v2 (`MCPServer`), C# SDK 2.x. Version numbers in the skills are dated; the skills detect the installed versions.

This covers the server side of an application's interface: designing the contract other code calls, building the service that serves it in the project's stack, and building MCP servers whose callers are agents. It proposes **three skills** in a new `jbf-api-` area: `jbf-api-design`, `jbf-api-service` and `jbf-api-mcp`. The stacks covered are Node (TypeScript), Python with FastAPI, and C# with ASP.NET Core.

## The jobs

### `jbf-api-design`: a contract that's consistent, documented and safe to change

When an agent designs a new API or changes an existing one, it writes down the contract first (resources, operations, request and response shapes, errors, pagination, auth), keeps it in an OpenAPI document that is either the source or generated from the code, checks it with a linter, and classifies every change as additive or breaking before it ships.

It prevents these failures:

- **An API shaped like the database:** tables exposed as resources, internal IDs and column names leaking, one endpoint per screen.
- **Inconsistent conventions:** mixed casing, plural and singular paths, three error shapes, dates in two formats, a different pagination style per endpoint.
- **Wrong HTTP semantics:** `200` with an error body, `POST` for reads, non-idempotent `PUT`, `404` and `403` used interchangeably, no `Retry-After` on `429`.
- **Unbounded lists:** collections without a limit, and offset pagination on large or fast-changing tables.
- **Unsafe retries:** creates and payments that run twice when a client retries, because there's no idempotency key.
- **Silent breaking changes:** a renamed field, a newly required parameter or a narrowed enum shipped to clients without a version, deprecation or migration note.
- **A spec that lies:** an OpenAPI file that drifted from the code, so generated clients and docs are wrong.

### `jbf-api-service`: a service built the way the stack expects

When an agent builds or changes an HTTP service, it follows the project's framework and layout, validates every input at the boundary, maps errors to the contract's error shape in one place, keeps handlers thin over a service layer, reads configuration from typed settings, and proves each endpoint with tests that call the running app in process.

It prevents these failures:

- **Unvalidated input:** request bodies, query strings and headers trusted as typed, so bad data reaches the database or crashes the handler.
- **Leaky errors:** stack traces, SQL and internal messages returned to clients; or every failure becoming a `500`.
- **Fat handlers:** business rules, queries and HTTP details tangled in one function, so nothing is testable without a server.
- **Blocking the event loop or thread pool:** sync I/O in async handlers, `.Result` in C#, CPU-heavy work on the request path.
- **Scattered configuration:** secrets in code, settings read from the environment in twenty places, no check at startup.
- **No operational basics:** no health and readiness endpoints, no request IDs in logs, no timeouts on outbound calls, no graceful shutdown.
- **Untested endpoints,** or tests that only exercise the service layer and miss routing, validation and serialization.

### `jbf-api-mcp`: MCP servers agents can actually use

When an agent builds an MCP server, it designs the tools around the tasks an agent will attempt (not one tool per endpoint by default), writes names, descriptions and schemas for a model reader, keeps responses small and paginated, returns errors that say what to try next, picks the transport for where the server runs, and tests the server with the MCP Inspector and a set of realistic task questions.

It prevents these failures:

- **Tools a model can't choose between:** vague names, overlapping tools, descriptions that don't say when to use each one.
- **Context floods:** tools that return whole records, every field, or unbounded lists.
- **Dead-end errors:** exceptions surfaced as protocol errors or messages with no next step.
- **Wrong transport and logging:** an HTTP server for a local tool, or a stdio server writing logs to stdout and corrupting the stream.
- **Unsafe tools:** destructive actions without the annotations clients use to ask for confirmation, secrets in tool output, local HTTP servers open to DNS rebinding.
- **Untested servers:** a server that compiles but that no agent has used to finish a real task.

## Where they sit

| Concern | Owner |
|---|---|
| Calling APIs from React and Next.js; server actions | `jbf-ui-data` |
| Tables, migrations and query speed under the API | `jbf-db-schema`, `jbf-db-performance` |
| API reference prose, guides and changelogs | `jbf-docs-write`, `jbf-docs-release` |
| **Resources, operations, errors, pagination, versioning, OpenAPI, breaking-change checks** | **`jbf-api-design`** |
| **Handlers, validation, error mapping, layering, config, health, logging, endpoint tests** | **`jbf-api-service`** |
| **MCP servers: tool design, SDKs, transports, Inspector, task evaluations** | **`jbf-api-mcp`** |
| Login, tokens, sessions, permissions | Backend: Auth group |
| Clean and hexagonal architecture, microservices, events | Backend: Architecture group |
| Queues and background jobs | Backend: Workflows group |
| Containers, CI and deployment | Infrastructure groups |

## Proposed shape

```
skills/jbf-api-design/
├── SKILL.md
└── references/
    ├── resources.md   # resources and operations from the client's tasks; naming, methods, status codes, nesting, actions that don't fit CRUD
    ├── shapes.md      # request and response bodies, Problem Details errors, pagination, filtering and sorting, idempotency keys, rate-limit headers, caching headers
    ├── evolution.md   # additive versus breaking changes, versioning, deprecation and sunset headers, migration notes
    ├── openapi.md     # design-first and code-first, structure and $ref reuse, examples, linting, diffing two versions
    ├── graphql.md     # schema design, nullability, pagination connections, mutation payloads, errors, depth and cost limits
    └── checks.md      # lint, breaking-change diff, review list
skills/jbf-api-service/
├── SKILL.md
└── references/
    ├── structure.md   # handler, service and data layers; where validation, errors and transactions live
    ├── node.md        # shared to every Node framework: TypeScript, schema validation, typed config, logging, outbound timeouts, shutdown
    ├── fastify.md     # plugins and encapsulation, route schemas, error handler, inject() tests
    ├── express.md     # Express 5 routers, middleware order, async errors, supertest
    ├── hono.md        # runtimes and adapters, validators, app.request() tests
    ├── nestjs.md      # modules, providers, pipes, exception filters, the testing module
    ├── nextjs.md      # route handlers: when the API belongs in the Next app, validation, errors, testing
    ├── fastapi.md     # routers, Pydantic models, dependencies, async and sync correctly, settings, exception handlers, testing
    ├── dotnet.md      # minimal APIs or controllers, DI lifetimes, options, ProblemDetails, built-in OpenAPI, cancellation, WebApplicationFactory
    ├── operations.md  # health and readiness, request IDs and structured logs, timeouts and retries on outbound calls, CORS, limits
    └── checks.md      # endpoint tests, contract test against the spec, error cases, a run against the local server
skills/jbf-api-mcp/
├── SKILL.md
└── references/
    ├── tools.md       # choosing tools from tasks, names, descriptions, schemas, annotations, response size, pagination, errors
    ├── servers.md     # TypeScript, Python and C# SDKs: setup, registering tools, resources and prompts, structured output
    ├── transports.md  # stdio versus Streamable HTTP, logging, auth, Origin checks and binding locally
    └── checks.md      # Inspector, a task evaluation run by a fresh subagent, review list
```

### `jbf-api-design` steps

1. **Find what's already true.** An existing OpenAPI or GraphQL schema, the framework's spec generation, the error shape, the pagination style, the versioning scheme, the linter and its rules, and who calls the API (own frontend, mobile, partners, the public).
2. **Classify:** Design (a new API or endpoint), Change (an existing one), or Review (an API or a diff).
3. **List the client's tasks,** then the resources and operations that serve them.
4. **Write the contract** in the spec: shapes, errors, pagination, auth, examples, following the project's conventions.
5. **Check:** lint the spec; for a Change, diff it against the deployed version and mark every breaking change.

**Done** when the reply shows the operations table, the spec change, the lint result, and for a Change each breaking change with its version or deprecation plan.

### `jbf-api-service` steps

1. **Find what's already true.** The framework and version, the layout, validation library, error handler, config loader, logging, test setup, and the spec the service must match.
2. **Classify:** New service, New endpoint, or Change.
3. **Build** handler, validation, service and data access in the project's pattern, with errors mapped to the contract.
4. **Test** each endpoint in process: success, validation failure, not found, unauthorized, conflict.
5. **Run** the service locally, call it, and compare the generated spec or responses with the contract.

**Done** when the reply lists each endpoint with its tests and results, the error cases covered, and the spec diff.

### `jbf-api-mcp` steps

1. **Find what's already true.** The language and SDK version, the service it wraps and its API docs, where it runs (local or remote) and who connects.
2. **List the tasks** an agent will do with it, then the tools that serve them.
3. **Write each tool:** name, description, input schema, annotations, response shape, errors.
4. **Build** with the SDK and the chosen transport.
5. **Check:** list and call every tool in the Inspector, then have a fresh subagent attempt the tasks with only the server.

**Done** when the reply lists the tools with their annotations, the Inspector results, and the task results with what was changed after them.

## Out of scope

- gRPC and other RPC frameworks, WebSockets and server-sent events beyond a mention.
- Authentication and authorization internals (the Auth group); the API skills only say where they plug in.
- Gateways, service meshes and API management products.
- Client SDK generation beyond pointing at the spec.

## Decisions

Taken on 2026-12-22.

1. **How to split.** Three skills: design with OpenAPI, service, MCP. Contract design is stack-free, MCP's reader is a model rather than a developer, and per-stack detail fits in references.
2. **Names and area.** `jbf-api-design`, `jbf-api-service`, `jbf-api-mcp`, all in one `jbf-api-` area.
3. **Node frameworks.** Fastify, Express, Hono, NestJS and Next.js route handlers, each in depth in its own reference, with the shared Node material in `node.md`. The project's framework always wins; for a new standalone service, Fastify; for an API that serves only its own Next.js app, route handlers in that app.
4. **GraphQL.** A design reference in `jbf-api-design` only.
5. **Spec first or code first.** Follow the project. For new APIs, FastAPI and ASP.NET Core generate the spec and the output is committed so changes show in review; Node writes the spec first unless the framework generates it.
6. **MCP languages.** TypeScript, Python and C#, all with working detail, TypeScript the deepest.
7. **MCP evaluations without scripts.** A written question set with expected answers, run by a fresh subagent connected only to the server.
8. **Where the agent runs things.** Start the service locally and call it; tests run in process. Calls to a deployed API or the wrapped third-party service are read-only and only after asking.
9. **Versions.** Detect the installed versions; facts checked against the official docs on 2026-12-22.
