# Checks

Fault injection runs **locally only**: the project's own processes, and brokers or stores in containers the project already defines (or that the user approves starting). Never against shared staging, production or third-party sandboxes beyond their test modes.

## Faults to inject

Run each that applies, and record the observed outcome against the designed one.

| Fault | How locally | Expect |
|---|---|---|
| slow dependency | a stub server that sleeps past the timeout; Toxiproxy latency; a test double with a delay | caller times out within budget, degrades or fails cleanly |
| failing dependency | stub returns `503`, then `500`, then `400` | retries only the transient ones, within the attempt limit; breaker opens after the threshold and fails fast |
| breaker recovery | stub recovers | breaker half-opens and closes; calls resume |
| crash between write and publish | kill the process (or throw) right after the transaction commits | the outbox relay publishes the message on restart; nothing lost |
| broker down | stop the broker container | writes still commit; outbox rows wait; relay catches up when it returns |
| duplicate delivery | publish the same message (same ID) twice | effect applied once |
| reordering | deliver version 2 before version 1 | final state reflects version 2 |
| poison message | a payload that always fails | retried to the limit, then dead-lettered with the error; other messages keep flowing |
| saga step failure | fail each step in turn (by index) | completed steps compensated in reverse order; saga ends in its failed state |
| compensation failure | fail a compensation, then let it succeed | retried until it succeeds; alerts if it exceeds the limit |
| step timeout | a participant that never replies | timeout fires; compensation handles "maybe happened" |

Automate the duplicate, reordering, poison and saga-step cases as tests with the broker or an in-memory transport the framework provides. Do the network faults with a stub or a proxy in an integration test where practical.

## Review list

- Every outbound call has a connect and request timeout within an overall budget.
- Retries only for transient errors and safe or idempotency-keyed operations, with exponential backoff and jitter, in one layer.
- Breakers on dependencies that can stall the caller, with fallbacks.
- No dual writes: messages after database changes go through an outbox or a transactional queue.
- Consumers are idempotent (dedupe table or natural idempotency), acknowledge after commit, and tolerate reordering.
- Poison messages dead-letter after a limit, with alerts and a replay path.
- Messages have IDs, types, versions and correlation IDs; contracts are documented and evolve additively.
- Trace context propagates through messages and jobs.
- No synchronous chains across services where async would do; no shared databases between services.
- Sagas have a compensation (or retry-forward rule) per step, per-step timeouts, persisted state, idempotent participants and stuck-saga detection.
- Brokers, frameworks and workflow engines added each have a stated need.
