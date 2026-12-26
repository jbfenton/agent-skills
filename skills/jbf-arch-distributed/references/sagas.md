# Sagas

A saga runs a business process across services that can't share a transaction: a sequence of local steps, each committed on its own, with a **compensation** for each step that undoes its business effect if a later step fails. Reserve stock → charge card → book shipment; if booking fails, refund the charge and release the stock.

First check the process really spans services. Inside one service with one database, a transaction is simpler and stronger.

## Orchestration or choreography

| | Orchestration | Choreography |
|---|---|---|
| How | one coordinator sends commands to each participant and tracks state | each service reacts to the previous service's event and emits its own |
| Visibility | the process is in one place, with its state queryable | the process exists only across several services' handlers |
| Fits | more than two or three steps, branching, timeouts, anything someone will ask "where is order 123?" about | two or three steps with a simple chain |

Prefer orchestration for anything non-trivial; choreography spreads one process across every service and makes changes and debugging hard.

## Use a workflow engine when there is one

A durable workflow engine (Temporal, which has TypeScript, Python and .NET SDKs, or the project's framework sagas such as Wolverine's or MassTransit's) persists the saga's state, retries steps, handles timers and survives restarts. If the project has one, write the saga on it; if the saga runs for hours or days, waits for people, or has many steps, recommend one to the user with its cost (a system to run or pay for). Building a workflow engine is the Workflows & background jobs group's subject. The rules below apply either way.

## Designing the saga

Write the steps as a table and show it to the user:

| Step | Action (participant) | Compensation | Retryable? | Timeout |
|---|---|---|---|---|

- **Order steps** so the hardest to undo comes last: reservations and holds early, irreversible effects (sending goods, emails) after every step that can fail. A step with no compensation is a pivot; everything after it must be retried until it succeeds rather than compensated.
- **Compensations** are business actions, not rollbacks: a refund, a release, a cancellation notice. They may leave a trace (a refunded charge), and that's correct.
- **Compensations must succeed eventually:** idempotent, retried with backoff, and treating "already undone" or "never happened" as success. A compensation that gives up leaves the saga stuck; after the retry limit it alerts a person.
- **Run compensations in reverse order** of the completed steps.
- **Per-step timeouts,** sized to each participant; a timeout means the step's outcome is unknown, so the compensation must handle "maybe happened".
- **Isolation:** other requests see intermediate states (stock reserved but not yet charged). Use explicit states (`pending`, `reserved`) and semantic locks so others don't act on them as final.

## State and messages

- The orchestrator persists the saga's state (current step, results needed for compensations such as the charge ID) after every transition, in its own table or the engine's store.
- Every command and reply carries the saga ID as correlation ID; participants are idempotent consumers (`messaging.md`) keyed by saga ID and step.
- The orchestrator publishes its commands through an outbox.
- Log each transition (saga ID, step, from-state, to-state), and expose a query or dashboard for sagas by state.

## Stuck sagas

A scheduled check finds sagas in a non-final state longer than expected, and either resumes them or alerts. Count completions, compensations and stuck sagas as metrics.
