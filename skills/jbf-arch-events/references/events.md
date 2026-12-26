# Events

## Modelling

- **Past-tense facts in the domain's language:** `SeatReserved`, `InvoiceIssued`, `PaymentRefunded`. Not CRUD diffs (`OrderUpdated { status: "shipped" }`), which lose why something changed and force every reader to infer it.
- **One fact per event,** with what readers need to understand it: `ItemAdded { sku, quantity, unitPrice }`, including values that were true at the time (the price then, not a reference to today's price).
- **Small aggregates:** a stream per aggregate instance that a command changes as a unit. Long-lived streams with thousands of events (an account open for years) are a modelling smell first and a snapshot candidate second; closing books ("period closed" summarising into a new stream) often fits the domain better.
- **Decide, then apply:** a command handler loads the aggregate by replaying its events, checks rules, and returns new events; applying an event only changes state, never checks rules or causes side effects, because it runs again on every replay.
- **Side effects** (emails, calls to other services) happen in subscribers after the events are stored, never during replay.

## Internal and integration events

Events in the store describe the aggregate's internals and change with it. Events published to other services are a contract (`jbf-arch-distributed`, Contracts): map internal events to a smaller set of stable integration events, rather than exposing the store's events directly.

## Versioning

Every event type ever written must stay readable.

- Give each event a schema version. Prefer additive changes: a new optional field with a default for old events.
- For changes that aren't additive (renamed fields, split events, changed meaning), write an **upcaster**: a function that turns an old version's payload into the current shape as it's read. Projections and aggregates then only know the current version. Marten has `Events.Upcast<Old, New>(…)`; elsewhere, a map from (type, version) to a transform in the deserializer.
- A changed meaning is a new event type, not a new version.
- Never edit stored events in place for a schema change. Copying a stream into a new, transformed stream is a last resort, done as a migration with the user's approval.

## Snapshots

A snapshot stores an aggregate's state at a version, so loading reads the snapshot and only later events. Add one only when measured load time needs it (typically streams in the hundreds or thousands of events). A snapshot is a cache: versioned, disposable, and rebuildable from the stream.

## Personal data

An append-only log conflicts with deletion requests (`jbf-privacy-data`). Decide before writing the first event:

- **Keep personal data out of events** where possible: events reference a person by ID, and the personal details live in a normal table that can be deleted.
- **Crypto-shredding:** encrypt personal fields per person with a key held outside the store; deleting the key makes those fields unreadable everywhere, including backups. Readers must handle the missing key (show "deleted user").
- **Store features:** Marten supports masking protected information in stored events and points to Tayra for crypto-shredding; check the store's current docs.

Projections built from the events must also forget the person: rebuild them, or handle the deletion event.
