# Checks

## Endpoint tests

In process, through the framework's client. For each endpoint, the cases that apply:

| Case | Assert |
|---|---|
| success | status, `Location` on create, body matches the response schema, no internal fields |
| validation failure | the contract's status (`400` or `422`), Problem Details body, field pointers for the bad fields |
| unknown fields | rejected or ignored, per the contract |
| not found | `404` with the contract's body, for a well-formed ID that doesn't exist |
| unauthenticated | `401` |
| forbidden | `403`, or `404` for another tenant's resource |
| conflict | `409` for a duplicate or a wrong-state transition |
| idempotency | a repeat with the same `Idempotency-Key` returns the first response and creates nothing new |
| unexpected error | a forced failure returns a generic `500` body with a request ID and no stack or message |

Run the full suite and report its result, not only the new tests.

## Contract

- **Generated spec:** regenerate it and `git diff` it against the committed file. The diff contains exactly the intended change; anything else is drift to explain or fix.
- **Hand-written spec:** check responses against it. If the project has a contract-testing tool (a request validator in tests, Schemathesis, Dredd, Prism in proxy mode), run it; otherwise compare the test responses with the spec's schemas for each new or changed operation.

## Local run

Start the service with the project's dev command and call each new or changed endpoint:

```sh
curl -i -X POST localhost:3000/v1/orders -H 'content-type: application/json' -d '{"customerId":"cus_1","lines":[]}'
```

Check the status line, `Content-Type`, `Location`, the request ID header and the body. Then confirm the readiness endpoint answers and the logs show one structured line per request with the request ID. Stop the server you started.

## Review list

For the Review branch, and as a last pass on your own work.

- **Boundary:** every body, query, path param and header used is parsed by a schema; handlers use only the parsed values; body size and list lengths are limited.
- **Errors:** one central mapper; domain errors carry statuses; unique violations become `409`; no stack traces, SQL, exception messages or upstream bodies reach clients.
- **Layers:** handlers hold no business rules or queries; services hold no HTTP types; transactions wrap related writes and contain no outbound calls.
- **Async:** no blocking calls on async paths (`.Result`, sync drivers in `async def`, sync file or crypto APIs in Node); cancellation passed through where the framework supports it.
- **Auth:** every protected route checks authentication, and every operation on a resource checks the caller may touch that resource.
- **Config:** typed and validated at startup; no secrets in code or committed files.
- **Outbound:** timeouts on every call; retries only when idempotent; shared clients, not one per request.
- **Operations:** liveness and readiness endpoints; request IDs in logs and responses; graceful shutdown; CORS only where needed, with explicit origins.
- **Contract:** responses match the spec; the generated spec is committed and current.
- **Tests:** each endpoint has the cases above that apply, through the in-process client.
