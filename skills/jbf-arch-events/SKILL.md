---
name: jbf-arch-events
description: Decides with the user whether event sourcing or CQRS fits a domain, then builds it on the project's store (a PostgreSQL events table, KurrentDB, Marten) with a stream per aggregate, appends checked by expected version, events as versioned past-tense facts with upcasting, snapshots only when measured, and projections that build read models with checkpoints, idempotent handlers and a tested rebuild. Use when considering or building event sourcing, an event store, CQRS or separate read models, projections or materialized views from events, audit history or temporal queries, event versioning, or reviewing an event-sourced system.
---

# Events

In an event-sourced system, the source of truth is the sequence of **facts** that happened (`OrderPlaced`, `ItemAdded`, `OrderShipped`), stored append-only in a **stream** per aggregate; current state is derived by replaying them, and read models are **projections** built from them. CQRS, separately, means the code that changes data and the code that reads it use different models; it's often paired with event sourcing but works fine without it.

**The simplest shape that fits.** Event sourcing earns its cost when the history itself is a requirement; for most data, a table with an audit log or a read model fed by an outbox is the lighter answer. The agent recommends, with the costs stated, and the user decides.

**The project wins.** Use its store, libraries and conventions. Facts about a version come from its docs; detect the installed versions.

## 1. Find what's already true

Read the domain code, the persistence layer, any events or outbox tables, projection code and read-model tables, and the libraries in use. List:

- the store: a PostgreSQL events table, KurrentDB (formerly EventStoreDB), Marten, the Python `eventsourcing` library, Emmett, Eventuous, or none
- the aggregates and their streams, and how appends check concurrency
- the event types, their versions, and how old versions are read
- the projections: what each builds, where it stores its checkpoint, inline or async, and whether a rebuild has ever been run
- where the UI reads after a write, and how it copes with projection lag
- personal data inside events

Then classify the request:

- **Decide:** whether to event-source a domain, or add a separate read model. Step 2.
- **Build:** a new event-sourced aggregate or projection. Steps 2–5.
- **Change:** a new event version, a changed projection, a rebuild, a store migration. Steps 3–5 for what changes.
- **Review:** run the review list in `references/checks.md` and report each finding as `<file>:<line> problem → fix`.

This step is done when the store, the aggregates and the projections are listed, or "none yet".

## 2. Decide the fit

Follow `references/fit.md`: name the requirement event sourcing would answer here (full history, temporal queries, audit that can't drift, rebuilding new read models from the past), compare it with the lighter options, and state the costs. Give the user a recommendation and let them decide. For CQRS without event sourcing, go straight to `references/projections.md` with the outbox from `jbf-arch-distributed` as the feed.

## 3. Model the events

Following `references/events.md`, write the **event model** for each aggregate and show it to the user before building:

| Command | Rules checked | Events emitted | State change |
|---|---|---|---|

Name events as past-tense domain facts, give each a schema version, and mark any personal data with how it'll be deleted.

## 4. Build

- The store and appends with expected version, from `references/store.md`.
- Aggregates that rebuild state from their events and decide new events from commands, with no side effects while replaying.
- Projections with checkpoints, idempotent handlers and a rebuild path, from `references/projections.md`.
- Integration with other services through an outbox or the store's subscriptions, with integration events kept separate from internal events (`jbf-arch-distributed`).

## 5. Check

Follow `references/checks.md`: the concurrency test (two appends at the same expected version, one fails), aggregate tests in given-events / when-command / then-events form, a replay of old event versions through the upcasters, a full projection rebuild that matches the live read model, and a restart mid-projection that applies nothing twice. Run these locally against the store in a container or a test database. Fix what fails and check again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. For a Decide, it contains the requirement, the lighter option considered, the recommendation and the costs. Otherwise it contains:

- the branch, the decision and the requirement it answers, with the costs stated
- the event model per aggregate, with versions
- the store, stream naming and how concurrency is checked
- each projection: what it builds, its checkpoint, inline or async, and how lag is handled in the UI
- the check results: concurrency, aggregate tests, replay of old versions, rebuild comparison, restart
- personal data in events and how deletion is honoured

A projection that hasn't been rebuilt from zero in a test isn't finished.
