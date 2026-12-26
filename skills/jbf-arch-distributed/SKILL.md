---
name: jbf-arch-distributed
description: Connects services, workers and external APIs so they survive failure, by choosing synchronous or asynchronous per interaction, putting timeouts, safe retries and circuit breakers on every call, writing messages through a transactional outbox, making consumers idempotent and order-tolerant, versioning message contracts, tracing with correlation IDs, and running multi-step processes as sagas with compensations or on a durable workflow engine. Proved with local fault injection. Use when services call each other, adding a message broker, queue or events, publishing after a database write, handling duplicate or lost messages, adding retries or circuit breakers, coordinating a distributed transaction or saga, or reviewing service-to-service code.
---

# Distributed

Once work crosses a process boundary, every call can be slow, fail, or succeed without the caller hearing back, and every message can arrive twice, late, or out of order. This skill designs each **interaction** for those failures. Three habits carry most of it: every call has a **timeout**; every message is written through an **outbox** in the same transaction as the change that caused it; every consumer is **idempotent**.

**The simplest shape that fits.** A function call inside one process beats a network call; a PostgreSQL-backed queue beats a new broker when the project already has PostgreSQL; a broker, a saga or a workflow engine each come in with a named need and a stated cost. Whether a module should be a separate service at all is `jbf-arch-structure`.

**The project wins.** Use its broker, client libraries, resilience library and messaging framework. Facts about a version come from its docs; detect the installed versions.

## 1. Find what's already true

Read the HTTP clients, broker clients and config, message handlers, job queues, outbox or event tables, and any messaging framework. List:

- the processes involved (services, workers, schedulers, third-party APIs) and every interaction between them, sync or async
- for each call: timeout, retries, backoff, circuit breaker, and whether the operation is safe to repeat
- the broker or queue (PostgreSQL table, RabbitMQ, Kafka, SQS and SNS, Azure Service Bus, Google Pub/Sub) and its delivery guarantees as configured
- how messages are published after a database write (directly, outbox, change data capture)
- how consumers handle duplicates, ordering, poison messages and dead letters
- message formats and versions; where contracts are documented (AsyncAPI, schemas, a shared package)
- correlation and trace propagation; any saga, process manager or workflow engine (Temporal, a framework's sagas)

Then classify the request:

- **Design:** new interactions or a new async flow. Steps 2–5.
- **Harden:** existing interactions that fail, hang, duplicate or lose work. Steps 2–5 for the affected interactions.
- **Saga:** a multi-step process across services. Steps 2–5 with `references/sagas.md`.
- **Review:** run the review list in `references/checks.md` and report each finding as `<file>:<line> problem → fix`.

This step is done when every interaction in scope is listed with its current failure handling.

## 2. Design the interactions

Following `references/choosing.md`, write an **interaction table** and show it to the user for new flows:

| From → to | Sync or async | Why | Guarantee needed | Timeout and retry | Idempotency | On failure |
|---|---|---|---|---|---|---|

Sync when the caller needs the answer to continue; async when it only needs the work to happen. For each async flow, name the guarantee the business needs (at-least-once with idempotent consumers is the usual answer) and check the broker as configured provides it.

## 3. Build

- Calls: timeouts, retries and breakers from `references/resilience.md`, through the project's resilience library.
- Messages: outbox, idempotent consumers, dead letters, contracts and tracing from `references/messaging.md`.
- Multi-step processes: `references/sagas.md`, on the project's workflow engine if it has one.

## 4. Inject faults locally

Follow `references/checks.md`: against local processes and brokers only, make the dependency slow, make it fail, kill the process between the database write and the publish, deliver a message twice and out of order, send a poison message, and fail each saga step. Record what happened each time.

## 5. Check

Confirm each fault ends in the designed outcome: the caller times out and degrades, no message is lost or applied twice, poison messages reach the dead-letter queue with an alert, and failed sagas compensate in reverse order. Run the tests. Fix what fails and check again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, and the interaction table
- each broker, saga or workflow engine added, with the need it answers and its cost
- the timeout, retry and breaker settings per call, and which operations are retried
- how messages are published and deduplicated, and where contracts and their versions live
- each injected fault and its observed outcome
- what the user must set up outside the code (broker config, dead-letter alerts, retention)

An interaction whose failure wasn't injected isn't finished.
