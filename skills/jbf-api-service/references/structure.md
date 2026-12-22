# Structure

The layers are about where each concern lives, not about folder names. Match the project's folders; a small service can keep all three layers for one feature in one file.

## The layers

| Layer | Owns | Knows nothing about |
|---|---|---|
| **Handler** (route, controller, endpoint) | parsing and validating input, auth checks, calling the service, status codes, response shape | SQL, business rules |
| **Service** (use case, domain function) | business rules, invariants, orchestration of several writes, transactions | HTTP: requests, responses, status codes, headers |
| **Data access** (repository, query module, the ORM directly) | queries and persistence | HTTP and rules |

Group by feature (`orders/routes`, `orders/service`, `orders/queries`) rather than by layer across the whole app, so a change to one feature touches one folder. Follow the project if it does otherwise.

Calling the ORM straight from the service is fine; add a repository layer only when the project already has one, or when the same queries are shared by several services. A repository that wraps every ORM method one to one adds code and nothing else.

## The boundary

Untrusted input is everything from the request: body, query string, path params, headers, cookies. At the handler:

- Parse it with a schema (Zod, TypeBox, Pydantic, DataAnnotations, class-validator: whatever the project uses) that sets types, required fields, lengths, ranges, formats and allowed values.
- Pass only the parsed result inward. The service never sees the raw request.
- Reject unknown fields or strip them, consistently (the contract says which).
- Set a body size limit, and limits on list lengths and string lengths in the schema.

Validation in the schema checks shape. Rules that need the database (the email is taken, the order is already shipped) belong in the service and come back as domain errors.

## Errors

Define a small set of domain errors, raised by services and mapped once, in the framework's central error handler:

| Domain error | Status |
|---|---|
| validation (from the boundary) | `400` or `422`, per the contract |
| not authenticated | `401` |
| not allowed | `403`, or `404` when existence would leak |
| not found | `404` |
| conflict (duplicate, wrong state) | `409` |
| precondition failed (stale `If-Match`) | `412` |
| rate limited | `429` |
| anything else | `500` |

The handler for unexpected errors logs the full error with the request ID and returns the contract's error body with a generic message and the request ID. It never returns the exception message, stack, SQL or upstream response. Database unique-constraint violations are translated to `409` in the data or service layer, not left to surface as `500`.

## Transactions

Several writes that must succeed or fail together run in one transaction, opened by the service (or a unit-of-work the framework provides) and not spread across handlers. Keep transactions short: no outbound HTTP calls, emails or queue publishes inside them. Side effects that must follow a commit go after it, or through an outbox table when they must not be lost.

## Async

- In async frameworks (Node, FastAPI's `async def`, ASP.NET Core), every I/O call is awaited and nothing blocks: no sync file or crypto calls on the request path in Node, no sync database driver in an `async def` in FastAPI, no `.Result` or `.Wait()` in C#.
- CPU-heavy work (image processing, big exports, report generation) goes to a background job or worker, and the endpoint returns `202`.
- Pass cancellation through where the framework offers it (`CancellationToken` in C#, `AbortSignal` in Node), so abandoned requests stop their database and HTTP calls.

## Authentication and authorization

This skill only places them: authentication runs once per request in middleware (or a dependency) and puts the caller on the request; authorization is checked per operation, in the handler or the service, against the resource being touched (does this caller own this order?), not just against a role. Implementing login, tokens and sessions is outside this skill.
