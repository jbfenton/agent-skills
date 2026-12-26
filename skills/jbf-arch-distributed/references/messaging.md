# Messaging

## The outbox: write and publish together

Saving a row and then publishing a message is a **dual write**: if the process dies, the broker is down, or the transaction rolls back after the publish, one happens without the other. The outbox makes them one transaction:

```sql
-- in the same transaction as the business change
INSERT INTO orders (...) VALUES (...);
INSERT INTO outbox (id, aggregate_type, aggregate_id, type, payload, created_at)
VALUES (gen_random_uuid(), 'order', $1, 'OrderPlaced', $2, now());
```

A relay then publishes outbox rows and marks them sent:

- **Polling relay:** a worker selects unsent rows in insertion order, publishes with broker confirms, then marks them sent. Where per-aggregate order matters, run one relay, or several that each own a share of aggregate IDs (hash of the ID); `FOR UPDATE SKIP LOCKED` lets several workers share rows without colliding, but only for messages whose order doesn't matter. It may publish a row twice if it dies after publishing and before marking, which is why consumers deduplicate.
- **Change data capture:** Debezium's outbox event router reads the outbox from the database log and routes each row to a topic (by `aggregatetype` by default). No polling, but a connector to run.
- **Framework outboxes:** Wolverine, MassTransit and NServiceBus provide one with EF Core or Marten; use it rather than hand-building.

Clean up sent rows on a schedule. With a PostgreSQL job queue in the same database, enqueueing the job in the transaction is already an outbox.

## Idempotent consumers (the inbox)

Every consumer assumes at-least-once delivery:

- **Deduplicate** by message ID in a processed-messages table with a unique constraint, written in the same transaction as the consumer's effect. A duplicate hits the constraint and is acknowledged without effect.
- Or make the effect **naturally idempotent**: upserts keyed by business IDs, "set status to shipped" rather than "increment shipped count", version checks that ignore stale updates.
- Effects outside the database (emails, third-party calls) carry an idempotency key derived from the message ID.
- **Acknowledge after** the effect commits, never before.

## Ordering

Don't rely on arrival order. Each message carries the entity's version or a timestamp from the source of truth; the consumer ignores a message older than what it has applied, or fetches current state from the owner when order matters. Where the broker offers per-key ordering (partition key, message group, session), key by the entity ID.

## Failures and dead letters

- Retry transient failures with backoff (the broker's redelivery, or a delay queue), a bounded number of times.
- **Poison messages** (fail every time: bad data, a bug) go to a dead-letter queue after the limit, with the error recorded. Someone gets alerted, and there's a documented way to inspect and replay them after a fix.
- Never block a whole queue or partition on one bad message.

## Contracts

A message is an API between teams; treat its schema like one (`jbf-api-design`).

- **Name events as past-tense facts** (`OrderPlaced`, `PaymentFailed`) and commands as imperatives (`SendInvoice`).
- An **envelope** with: message ID, type, schema version, time, source, correlation and causation IDs, and the payload. CloudEvents 1.0 is a standard envelope with bindings for HTTP, Kafka and AMQP.
- **Evolve additively:** add optional fields; never rename, remove or change a field's meaning in place. A breaking change is a new type or version published alongside the old until consumers move.
- **Document** the channels and schemas where consumers find them: AsyncAPI (3.x), JSON Schema or Avro/Protobuf with a schema registry, or a shared contracts package. Consumers ignore fields they don't know.
- Keep payloads small and free of secrets; include what consumers need to act or an ID to fetch it. Personal data in messages follows `jbf-privacy-data` (brokers retain and replay).

## Tracing

Propagate a correlation ID and the W3C `traceparent` header from the incoming request into every message and job, and back into logs, so one flow can be followed across processes. OpenTelemetry instrumentation for the broker client does this; its messaging conventions are still marked in development, so attribute names may change.
