# Operational basics

Every service has these before it's deployed. For an existing service, add what's missing only when the request touches it, and list the rest as gaps.

## Health

- **Liveness** (`/livez` or `/healthz`): the process is up and can answer. It checks nothing external, so a database outage doesn't make the platform restart every instance.
- **Readiness** (`/readyz`): the service can do its job; it checks the database and anything without which every request fails. Load balancers stop sending traffic while it fails.
- Both are cheap, unauthenticated, excluded from request logs and rate limits, and return no internals.

## Request IDs and logs

- Accept `X-Request-Id` (or the W3C `traceparent`) from the caller or gateway, generate one when absent, put it on every log line for the request, and return it in the response and in error bodies.
- One structured (JSON) log line per request: method, route template (`/v1/orders/:id`, not the raw path), status, duration, request ID, caller ID when known.
- Errors are logged once, where they're handled, with the stack. Expected `4xx`s log at info or not at all; `5xx`s at error.
- Never log secrets, tokens, passwords, full request bodies, or personal data beyond what the project allows.
- If the project uses OpenTelemetry, use its instrumentation for traces and metrics instead of hand-rolled timing.

## Timeouts and limits

- A timeout on every outbound call (HTTP, database statement, cache), shorter than the inbound request's timeout.
- Retries only for idempotent operations, with exponential backoff and jitter, and a cap.
- A maximum request body size, and maximum page sizes and list lengths in schemas.
- Rate limits on authentication endpoints and anything expensive, per caller or per IP, returning `429` with `Retry-After`.

## CORS

Only when browsers on other origins call the API. List the allowed origins explicitly from config; never reflect any origin while allowing credentials. Allow only the methods and headers the API uses, and expose the headers clients need to read (`Location`, `ETag`, `X-Request-Id`). Same-origin APIs (a Next.js app's own routes) need no CORS at all.

## Shutdown

On `SIGTERM`: fail readiness, stop accepting new connections, finish in-flight requests within a deadline shorter than the platform's kill timeout, close pools, exit `0`. Each framework reference shows the hook.

## Config and secrets

All settings come from the environment (or the platform's config), parsed and validated at startup into a typed object. The service refuses to start with a missing or malformed required setting, naming it. Secrets come from the platform's secret store; `.env` files are for local development and are gitignored.
