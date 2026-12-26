# Checks

Run against the store locally: a PostgreSQL test database or the store in a container the project defines (or that the user approves starting).

## Tests

| Test | How | Expect |
|---|---|---|
| **concurrency** | load an aggregate twice, append from both at the same expected version | the second append fails with the store's version conflict; the handler retries or rejects as designed |
| **aggregate behaviour** | given past events, when a command, then the new events (or the rule violation) | each rule has a passing and a failing case; no database needed |
| **replay old versions** | stored fixtures of every old event version, read through the deserializer and upcasters | each becomes the current shape; aggregates and projections accept them |
| **rebuild** | build the projection from zero into a fresh table, compare with the live read model after the same events | identical rows |
| **restart** | stop the projection mid-batch (throw after some events), restart | each event applied once; checkpoint and read model agree |
| **duplicate event** | apply the same event twice to an idempotent handler | read model unchanged by the second |
| **lag** | append, then read immediately through the UI's path | the designed read-your-writes behaviour |
| **deletion** | run the personal-data deletion for a test person | their data is unreadable in events (shredded or absent) and gone from every read model |

## Review list

- Event sourcing is used where a named requirement needs it; the rest of the system uses tables.
- Streams per aggregate; appends always pass an expected version; conflicts are handled.
- Events are past-tense domain facts with schema versions; no CRUD-diff events.
- Applying events has no side effects or rule checks; side effects happen in subscribers after storage.
- Every old event version has an upcaster or stays readable, with fixtures in tests.
- Stored events are never edited in place.
- Integration events for other services are separate from internal events and go out through an outbox or subscription.
- Projections store checkpoints atomically with their updates or are idempotent; failures stop and alert.
- Every projection can be rebuilt from zero, into a new table, by a tested command.
- Projection lag is monitored; the UI handles read-your-writes.
- Snapshots only where measured; treated as disposable.
- Personal data is kept out of events or crypto-shredded, and read models forget deleted people.
- For a hand-rolled PostgreSQL store, the global-order gap is handled.
