# Resilience for calls

Checked on 2026-12-23 against each library's docs; detect the installed versions.

## Timeouts on every call

A call without a timeout waits as long as the remote side or the OS lets it, holding a worker, a connection and the caller's own request. Set:

- a **connect timeout** (short, about a second) and a **request timeout** sized from the callee's normal latency (a few times its p99), below the caller's own deadline
- an **overall budget** for the operation including retries, so retries can't stretch a request past what its own caller allows
- the same discipline for database queries, cache calls and broker publishes

Defaults vary and are often too long: Node's `fetch` has no overall request timeout of its own (pass `signal: AbortSignal.timeout(ms)`); httpx defaults to 5 seconds of inactivity; .NET's `HttpClient.Timeout` defaults to 100 seconds.

## Retries that help

- Retry only **transient** failures: connection errors, timeouts, `502`, `503`, `504`, `429` (honouring `Retry-After`), `408`. Never `400`, `401`, `403`, `404`, `409` or `422`.
- Retry only **safe** operations: reads, and writes made idempotent with an idempotency key the callee honours. A retried `POST /charges` without a key is a double charge.
- **Exponential backoff with jitter**, a small attempt count (2–3 within a request), and the overall budget above. Without jitter, all clients retry in lockstep.
- Retry in **one layer**. Retries in the client, the service mesh and the caller multiply (3 × 3 × 3 = 27 attempts).
- Longer recovery belongs in a queue, not a request: hand the work to a job that retries over minutes or hours.

## Circuit breakers

When a dependency is failing, a breaker stops calling it for a while and fails fast, so callers don't pile up waiting and the dependency gets room to recover. It opens after a failure ratio or count over a window, stays open for a break period, then lets a trial request through (half-open). Put breakers on dependencies that can stall the caller; give the open state a **fallback** (cached data, a degraded response, "try again later").

## Bulkheads and load shedding

Limit concurrent calls per dependency (a semaphore, a separate connection pool) so one slow dependency can't use every worker. When overloaded, reject early with `503` and `Retry-After` rather than queue without bound.

## Per stack

- **.NET:** `Microsoft.Extensions.Http.Resilience` on `HttpClient`: `AddStandardResilienceHandler()` gives rate limiting, a 30-second total timeout, three retries with exponential backoff and jitter, a circuit breaker and a 10-second attempt timeout by default. Call `DisableForUnsafeHttpMethods()` on its retry options so `POST`, `PUT`, `PATCH` and `DELETE` aren't retried unless they're idempotent. Polly v8 (`ResiliencePipelineBuilder` with `AddRetry`, `AddCircuitBreaker`, `AddTimeout`) for non-HTTP calls.
- **Node:** `AbortSignal.timeout(ms)` on `fetch`; cockatiel (`retry`, `handleAll`/`handleWhen`, `ExponentialBackoff`, `circuitBreaker` with `ConsecutiveBreaker` or a sampling breaker, `timeout`, combined with `wrap`) or opossum for breakers. Both current majors need Node 22 or later.
- **Python:** set httpx timeouts explicitly (`httpx.Timeout(connect=…, read=…)`); stamina (`@stamina.retry(on=httpx.HTTPError, attempts=3)`, which adds backoff with jitter on top of tenacity) or tenacity (`stop_after_attempt`, `wait_random_exponential`); breakers from a library such as `pybreaker` or `aiobreaker`, checking it's maintained.
- **Service mesh** retries and timeouts (Istio, Linkerd) count as a layer: coordinate them with the app's, don't stack both.
