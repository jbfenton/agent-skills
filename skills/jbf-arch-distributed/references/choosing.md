# Choosing per interaction

## Sync or async

| Use | When |
|---|---|
| **Synchronous call** (HTTP, gRPC) | the caller needs the result now to answer its own request (a price, an authorisation, a lookup), and the callee is fast and usually up |
| **Asynchronous command** (a message to one consumer) | the work must happen but the caller doesn't wait for it (send the email, generate the PDF, charge the renewal) |
| **Event** (published to whoever subscribes) | something happened that others may react to (`OrderPlaced`); the publisher doesn't know or care who listens |
| **In-process call or event** | both sides are modules in the same deployable; no network needed |

Every synchronous hop multiplies failure: a request through three services each at 99.9% is up 99.7% at best, and as slow as the slowest. Chains of synchronous calls across services are the first thing to question. Async moves the failure out of the request: the caller succeeds, and the work retries until it's done.

Async has its own costs: eventual consistency (the UI shows "processing"), harder debugging, and the delivery guarantees below.

## Delivery guarantees

- **At-most-once:** may lose messages. Acceptable only for data where loss is fine (metrics samples).
- **At-least-once:** may duplicate. The practical default for business messages; consumers must be idempotent.
- **Exactly-once** is a property of a specific system boundary, not end to end: Kafka transactions cover Kafka-to-Kafka processing; Google Pub/Sub's exactly-once applies to pull subscriptions within a region; SQS FIFO deduplicates within a five-minute window; Azure Service Bus deduplicates by `MessageId` within a configured window. Any side effect outside that boundary (a database write, an email) still needs idempotency.

**Ordering** is usually per key at best (a Kafka partition, an SQS FIFO message group, a Service Bus session, a Pub/Sub ordering key), and costs throughput. Design consumers to tolerate reordering (version checks, state machines that ignore stale events) rather than relying on global order.

## Picking a transport

Checked on 2026-12-23; detect the project's versions.

- **PostgreSQL table** (an outbox plus a job queue on `SELECT … FOR UPDATE SKIP LOCKED`; libraries such as pg-boss and Graphile Worker for Node, PGMQ as an extension): no new infrastructure, transactional with the app's data. Fits most apps until throughput or fan-out outgrow it. Job queues in depth belong to the Workflows & background jobs skills.
- **RabbitMQ** (4.x): work queues and routing. Use quorum queues for durability (classic mirrored queues were removed in 4.0), publisher confirms and manual consumer acks; quorum queues dead-letter or drop a message after a delivery limit (20 by default since 4.0).
- **Kafka** (4.x, KRaft only): a durable, replayable log with high throughput and many consumer groups; ordering per partition; the idempotent producer is on by default. Fits event streams, many independent consumers and replay. More to operate; managed offerings reduce that.
- **Cloud queues:** SQS (standard is at-least-once with best-effort order; FIFO for ordering and deduplication; visibility timeout 30 seconds by default; dead letters after `maxReceiveCount`) with SNS for fan-out; Azure Service Bus (sessions, duplicate detection, dead letters); Google Pub/Sub (ordering keys, exactly-once on pull subscriptions).

Messaging frameworks (Wolverine and MassTransit in .NET, NServiceBus, FastStream in Python) add outboxes, retries and sagas on top of a transport; use the project's if it has one, and check the current licence before adding one.

## Third-party APIs

Treat them as unreliable dependencies: timeouts, retries only where the API is idempotent or takes an idempotency key, a breaker, and a queue in front when the user doesn't need the result immediately. Respect their rate limits (`429` and `Retry-After`).
