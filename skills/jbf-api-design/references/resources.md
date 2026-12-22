# Resources and operations

## From tasks to resources

A resource is a thing clients care about, named the way they'd name it: `orders`, `invoices`, `members`. It often maps to a table, but it doesn't have to:

- Hide storage: join tables, audit columns, internal flags and surrogate keys that clients never need stay out.
- One table can back several resources (`/users/{id}` and `/me`), and one resource can span several tables (an order with its lines).
- A screen is not a resource. When one screen needs data from five resources, prefer composing on the client, or a purpose-built read endpoint named for what it returns (`/dashboard-summary`), over bending general resources to fit.

Write the task list first; every operation should serve at least one task. An operation that serves none is speculative: leave it out until a client needs it.

## Paths

- Collections are plural nouns: `/orders`, `/orders/{orderId}`.
- Nest one level when the child only makes sense inside the parent: `/orders/{orderId}/lines`. Deeper than that, give the child its own top-level collection with a filter: `/shipments?orderId=…`.
- IDs in paths are opaque strings to the client, even when they're integers in the database. Prefer non-sequential IDs (UUIDs, prefixed IDs like `ord_…`) for anything public, so counts and neighbours can't be guessed.
- Use the project's case for path segments; `kebab-case` is the common default (`/payment-methods`).

## Methods

| Method | Meaning | Safe | Idempotent | Typical success |
|---|---|---|---|---|
| `GET` | read | yes | yes | `200` |
| `HEAD` | read headers only | yes | yes | `200` |
| `POST` | create in a collection, or run an action | no | no (make it so with an idempotency key) | `201` with `Location`, or `200`/`202` for actions |
| `PUT` | replace the whole resource at a known URL, or create it there | no | yes | `200`, or `201` if created |
| `PATCH` | change some fields | no | not by default | `200` |
| `DELETE` | remove | no | yes | `204`, or `200` with a body |

- **Safe** means no side effects the client asked for: a `GET` must never change state, because crawlers, prefetchers and retries call it freely.
- **Idempotent** means repeating the request leaves the same state. Clients and proxies retry idempotent requests on network failure, so a `PUT` or `DELETE` that does something different the second time is a bug.
- `PATCH` bodies: say which format. A JSON merge patch (`application/merge-patch+json`: send the fields to change, `null` to clear) suits most APIs; JSON Patch (`application/json-patch+json`, a list of operations) is for when clients need array edits or tests.
- A second `DELETE` of the same resource returns `404` or `204`; pick one and document it.

## Actions that aren't CRUD

Some operations are verbs: cancel, approve, refund, resend. Two honest shapes:

- **A state change** on the resource: `PATCH /orders/{id}` with `{"status": "cancelled"}`, when the transition is just a field and the server validates it.
- **An action sub-resource:** `POST /orders/{id}/cancellation` or `POST /orders/{id}:cancel` (match the project), when the action has its own inputs, side effects (refunds, emails) or can fail in its own ways.

Long-running work: `202 Accepted` with a `Location` to a job resource (`/jobs/{id}`) the client polls, or a webhook when it finishes.

## Status codes

Use the narrowest code that's true, and the same code for the same situation everywhere.

| Code | When |
|---|---|
| `200` | success with a body |
| `201` | created; `Location` header names the new resource |
| `202` | accepted for async processing |
| `204` | success, no body |
| `304` | not modified (conditional `GET`) |
| `400` | malformed request: unparseable JSON, wrong types |
| `401` | no valid credentials; send `WWW-Authenticate` |
| `403` | authenticated but not allowed |
| `404` | not found, **or** exists but the caller may not know it exists |
| `405` | method not supported on this path; send `Allow` |
| `409` | conflicts with current state: duplicate, wrong state for the transition |
| `412` | a precondition (`If-Match`) failed |
| `415` | unsupported `Content-Type` |
| `422` | well-formed but fails validation (business rules, field constraints) |
| `429` | rate limited; send `Retry-After` |
| `500` | the server's bug; never for client mistakes |
| `503` | temporarily unavailable; send `Retry-After` when known |

- `400` versus `422`: many APIs (and FastAPI by default) use `422` for every validation failure. Follow the project; what matters is one rule applied everywhere.
- `403` versus `404`: when revealing that a resource exists is itself a leak (another tenant's order), return `404`.
- Never return `200` with an error in the body. Clients, proxies, retries and monitoring all read the status.
