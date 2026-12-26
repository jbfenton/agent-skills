# Design: architecture and distributed systems skills

Status: built in `skills/jbf-arch-structure/`, `skills/jbf-arch-distributed/` and `skills/jbf-arch-events/` (2026-12-23). Checked against the official sources that day: dependency-cruiser, eslint-plugin-boundaries (v6+ rule `boundaries/dependencies`), Nx module boundaries, Turborepo boundaries (experimental), import-linter, NetArchTest and ArchUnitNET; cockatiel 4 and opossum 10 (Node 22+), stamina, tenacity, httpx's 5-second default, `Microsoft.Extensions.Http.Resilience` defaults; Kafka 4.4 (KRaft only), RabbitMQ 4.4 (quorum queues, delivery limit 20), SQS, Azure Service Bus, Google Pub/Sub exactly-once scope, CloudEvents 1.0.2, AsyncAPI 3.1, OpenTelemetry messaging conventions (in development), Debezium 3.8 outbox router, PostgreSQL 19; KurrentDB clients, Marten (v10 docs), Emmett, `eventsourcing` 9.5, Eventuous. Not confirmed that day: MassTransit's current licensing, KurrentDB's licence and current server version; the skills tell the agent to check those.

This covers how a backend is shaped once it outgrows one file of handlers: how code is divided into modules and where dependencies may point, when (and whether) to split into services, how processes talk to each other reliably, and, for the systems that need it, event sourcing with CQRS read models. It proposes **three skills**: `jbf-arch-structure`, `jbf-arch-distributed` and `jbf-arch-events`. They build on `jbf-api-service` (one service's handlers, config and operations) and `jbf-db-schema` (tables).

The stance the skills take: **the simplest shape that meets a stated need.** Most apps are best served by a modular monolith with one database. Layers, ports, separate services, message brokers, sagas and event sourcing each solve a specific problem and each carry a cost; an agent adds one only when it can name the problem it solves in this project, and says what it costs. A lot of architecture advice presents these patterns as the default, and agents follow that advice into ceremony: four layers and six interfaces for a CRUD endpoint, microservices for a team of two, event sourcing for a settings page.

## The jobs

### `jbf-arch-structure`: modules with boundaries that hold

When an agent sets up or reorganises a codebase, it divides it into modules by business capability (orders, billing, catalog), gives each a small public surface, keeps dependencies pointing one way (feature code depends on the domain, not the reverse; nothing reaches into another module's internals or tables), puts external systems behind interfaces where swapping or faking them pays off, and enforces the rules with an import-boundary check in the lint or test run. It also handles the decision to split a module into a separate service: the reasons that justify it, the costs, and the strangler route.

It prevents these failures:

- **Ceremony:** every endpoint routed through controller, use case, interactor, repository interface and mapper when the logic is three lines.
- **The big ball of mud:** any file imports any other; modules share tables and reach into each other's internals.
- **Framework in the core:** business rules that can only run with an HTTP request or an ORM session.
- **Boundaries in name only:** a folder layout with no check, eroding with each change.
- **Premature services:** a split that turns function calls into network calls, local transactions into sagas and one deploy into many, with no team or scaling reason.
- **The distributed monolith:** services that share a database or must deploy together.

### `jbf-arch-distributed`: calls and messages that survive failure

When an agent connects two processes (services, workers, third-party APIs), it picks synchronous or asynchronous for each interaction, and makes it survive the failures networks produce: timeouts on every call, retries only for safe operations with backoff and jitter, circuit breakers where a dependency can stall the caller, idempotent consumers, the transactional outbox so a database write and its message can't diverge, versioned message contracts, and correlation IDs for tracing. Multi-step processes across services become sagas with compensations, or, where the project has one, a durable workflow engine.

It prevents these failures:

- **Dual writes:** saving a row then publishing a message, losing one when the process dies between them.
- **Hanging calls:** no timeout, so one slow dependency exhausts every worker.
- **Retry storms:** unbounded immediate retries of non-idempotent requests.
- **Duplicates and ordering:** consumers that assume exactly-once, in-order delivery.
- **Partial failure with no way back:** step 3 of 4 fails and steps 1 and 2 stay applied.
- **Breaking contracts:** a renamed event field that breaks every consumer at deploy.
- **Untraceable flows:** no correlation ID across a request, its messages and its jobs.

### `jbf-arch-events`: event sourcing and CQRS where they earn their keep

When a domain needs a full history (audit, temporal queries, "what did we know on 3 March"), the agent decides with the user whether event sourcing fits, then builds it on the project's store (a PostgreSQL events table, KurrentDB, Marten): streams per aggregate, append with optimistic concurrency, events as versioned past-tense facts, upcasting for old versions, snapshots only when measured load needs them, and projections that build read models with checkpoints, idempotent handlers and a tested rebuild. CQRS without event sourcing (a separate read model fed from the write side) is covered as the lighter option.

It prevents these failures:

- **Event sourcing by default:** an append-only log for data nobody needs the history of.
- **Lost updates:** appends without an expected version, so concurrent commands overwrite each other's decisions.
- **Events as CRUD diffs** (`OrderUpdated { fields }`) instead of domain facts.
- **Unversioned events** that break replay when the schema changes.
- **Projections that can't be rebuilt,** have no checkpoint, or double-apply on restart.
- **Personal data in an immutable log** with no way to honour deletion.
- **Read-your-writes surprises:** the UI reads a projection that hasn't caught up, with no plan for it.

## Where they sit

| Concern | Owner |
|---|---|
| One service's routes, validation, errors, config, health checks | `jbf-api-service` |
| HTTP contracts between services | `jbf-api-design` |
| **Modules, dependency rules, layers and ports, boundary checks, splitting into services** | **`jbf-arch-structure`** |
| **Sync and async communication, resilience, outbox and inbox, message contracts, sagas** | **`jbf-arch-distributed`** |
| **Event stores, aggregates and streams, event versioning, projections, CQRS read models** | **`jbf-arch-events`** |
| Tables, constraints, indexes, migrations (including outbox and events tables) | `jbf-db-schema` |
| Durable workflow engines (Temporal and similar), job queues | Backend: Workflows & background jobs group |
| Decision records for architecture choices | `jbf-docs-write` |
| Metrics, traces and dashboards for these systems | Infrastructure: Observability group |
| Brokers and clusters as infrastructure (Kafka, RabbitMQ, cloud queues) | Infrastructure groups |

## Proposed shape

```
skills/jbf-arch-structure/
├── SKILL.md
└── references/
    ├── modules.md     # dividing by capability, public surfaces, data ownership, the modular monolith
    ├── layers.md      # when layers and ports pay off and when they don't; keeping frameworks at the edge
    ├── boundaries.md  # enforcing import rules per stack (dependency-cruiser, eslint boundaries, import-linter, .NET architecture tests)
    ├── splitting.md   # reasons to split a service, its costs, strangler fig, extracting data
    └── checks.md      # boundary check run, cycle check, review list
skills/jbf-arch-distributed/
├── SKILL.md
└── references/
    ├── choosing.md    # sync or async per interaction; queues, pub/sub, streams; what each broker guarantees
    ├── resilience.md  # timeouts, retries with backoff and jitter, circuit breakers, bulkheads, per stack
    ├── messaging.md   # outbox, inbox and idempotent consumers, ordering, dead letters, contracts and versioning, tracing
    ├── sagas.md       # orchestration and choreography, compensations, timeouts, when to use a workflow engine
    └── checks.md      # fault injection locally, duplicate and reorder tests, review list
skills/jbf-arch-events/
├── SKILL.md
└── references/
    ├── fit.md         # when event sourcing fits; CQRS without it; the costs to state
    ├── store.md       # streams, append with expected version, the PostgreSQL schema, KurrentDB, Marten
    ├── events.md      # naming and modelling facts, versioning and upcasting, snapshots, personal data
    ├── projections.md # read models, checkpoints, idempotency, rebuilds, lag and read-your-writes
    └── checks.md      # concurrency test, replay and rebuild test, review list
```

### Common steps

Each skill follows the house pattern: **find what's already true** (module layout, imports, brokers, stores, existing patterns), classify the branch (design, change, review), **name the need** each pattern answers before adding it and show the user the design (module map, interaction table, event model), build on the project's tools, and **check** with something that fails on the problem: a boundary check that goes red on a forbidden import, a consumer test that sends the same message twice, a rebuild that must reproduce the read model. Done means the reply shows the design, the need each pattern answers, and the evidence.

## Out of scope

- Running brokers and clusters in production (sizing, replication, operations).
- Service meshes and network policy (Infrastructure: Kubernetes & service mesh).
- Building a workflow engine or an event store from scratch beyond a PostgreSQL table.
- Distributed consensus, CRDTs and multi-region data replication.
- Enterprise architecture frameworks and diagrams for their own sake.

## Decisions

Taken on 2026-12-23.

1. **How to split.** Three skills: structure; distributed communication with sagas; event sourcing with CQRS and projections.
2. **Default stance.** The simplest shape that fits: a modular monolith by default, and each heavier pattern added only with a named need and its cost stated.
3. **Where sagas live.** In `jbf-arch-distributed`, handing off to a durable workflow engine when the project has one or the saga is long-running.
4. **Names and area.** A new `jbf-arch-` area: `jbf-arch-structure`, `jbf-arch-distributed`, `jbf-arch-events`.
5. **Coverage.** Node and TypeScript, Python, .NET. Brokers: a PostgreSQL-backed outbox and queue first, then RabbitMQ, Kafka and the cloud queues as notes. Event stores: PostgreSQL table, KurrentDB, Marten.
6. **Where the agent runs things.** Locally only: brokers and stores in containers the project already defines (or the user approves), fault injection against local processes, never against shared environments.
7. **Versions.** Detect the installed versions; facts checked against the official docs before building.
