# The event store

Checked on 2026-12-23 against each store's docs; detect the installed versions.

## What the store must do

- **Append-only** streams, one per aggregate instance, named `<type>-<id>` (`order-6f1c…`).
- **Append with an expected version:** the command handler read the stream at version *n*; the append succeeds only if the stream is still at *n*. A concurrent append fails, and the handler reloads and retries (or rejects). Without this, two commands both decide on stale state and both write.
- **Ordered reads** of one stream, and of all events in a global order, for projections.
- **Subscriptions** (or polling by global position) that let projections and integrations follow new events and resume from a checkpoint.
- Each event stored with: event ID, stream ID, version in the stream, type, schema version, payload, metadata (correlation and causation IDs, user, time).

## PostgreSQL table

```sql
CREATE TABLE events (
  global_position bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_id        uuid NOT NULL UNIQUE,
  stream_id       text NOT NULL,
  version         int  NOT NULL,
  type            text NOT NULL,
  schema_version  int  NOT NULL DEFAULT 1,
  data            jsonb NOT NULL,
  metadata        jsonb NOT NULL DEFAULT '{}',
  transaction_id  xid8 NOT NULL DEFAULT pg_current_xact_id(),
  recorded_at     timestamptz NOT NULL DEFAULT now(),
  UNIQUE (stream_id, version)
);
CREATE INDEX events_read_order ON events (transaction_id, global_position);
```

- **Concurrency:** the `UNIQUE (stream_id, version)` constraint is the check. Append events numbered `expected + 1 …` in one transaction; a unique violation means someone else appended first.
- **Global order gap:** identity values are assigned when rows are inserted but become visible when transactions commit, so a projection reading `global_position > checkpoint` can skip an event from a slow transaction that commits after a later one. Guard against it: have readers take only events whose transaction has finished, ordered and checkpointed by the pair (transaction ID, position) rather than position alone, because a transaction can get its ID early and insert late:

  ```sql
  SELECT * FROM events
  WHERE (transaction_id, global_position) > ($checkpoint_tx, $checkpoint_pos)
    AND transaction_id < pg_snapshot_xmin(pg_current_snapshot())
  ORDER BY transaction_id, global_position
  LIMIT 500;
  ```

  Or serialise appends with an advisory lock where throughput allows, or use a library that handles it (Marten, Emmett's PostgreSQL store, the Python `eventsourcing` library). Don't hand-roll a store without solving this.
- Use an outbox or `LISTEN/NOTIFY` as a wake-up signal for subscribers, with polling as the source of truth.

## KurrentDB

The database formerly called EventStoreDB, now from Kurrent. Clients: `@kurrent/kurrentdb-client` (Node), `kurrentdbclient` (Python), `KurrentDB.Client` (.NET).

- Append with an expected state or revision (`StreamState.NoStream` for a new stream, the last read revision otherwise; the Python client spells it `StreamState.NO_STREAM`); a mismatch raises a wrong-expected-version error.
- Catch-up subscriptions for projections the app checkpoints itself; persistent subscriptions for competing consumers with the server tracking position.
- Check the licence and editions for the version in use; they have changed with the rebrand.

## Marten (.NET on PostgreSQL)

- `session.Events.StartStream<Order>(id, events)` for new streams (it throws if the stream exists); `session.Events.Append(id, expectedVersion, events)`, where the expected version is the stream's version *after* the append; `FetchForWriting<T>(id)` loads the aggregate and enforces optimistic concurrency on save, and is the API Marten recommends for command handlers.
- Projections with lifecycles `Inline` (same transaction), `Async` (the async daemon), `Live` (built on read); snapshots through `Projections.Snapshot<T>()`.
- Pairs with Wolverine for command handling and the outbox.

## Other libraries

- **Python:** the `eventsourcing` library, with PostgreSQL support.
- **Node:** Emmett, with `@event-driven-io/emmett-postgresql`; check its maturity for the project's needs.
- **.NET:** Eventuous (KurrentDB, PostgreSQL, SQL Server).

Kafka is a log, not an event store: it doesn't offer per-stream reads with an expected-version check. Use it to distribute events, not as the source of truth for aggregates.
