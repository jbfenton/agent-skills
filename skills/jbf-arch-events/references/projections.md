# Projections and read models

A projection reads events in order and builds a **read model** shaped for one set of queries: a table per screen, a search index, a cache, a report. Each read model belongs to one projection, and it's disposable: it can be deleted and rebuilt from the events at any time.

## Inline or async

| | Inline | Async |
|---|---|---|
| How | updated in the same transaction as the append | a background worker follows the event stream |
| Consistency | read your own writes immediately | lag of milliseconds to seconds, more under load or during rebuilds |
| Cost | slows every write; a failing projection fails the write | independent; needs checkpoints, monitoring and lag handling |
| Fits | the read model the command's own UI needs right away, in the same database | everything else, especially search indexes, reports and cross-aggregate views |

Default to async for read models outside the write's own database; keep inline ones few.

## Checkpoints and idempotency

- The projection stores the position of the last event it applied (for a hand-rolled PostgreSQL store, the (transaction ID, position) pair from `store.md`), **in the same transaction as the read-model update** when both live in the same database. Then a crash resumes exactly where it left off.
- When the read model lives elsewhere (a search index), the checkpoint can't share its transaction, so handlers must be **idempotent**: upserts keyed by IDs, and each row records the stream version it reflects so an older event is ignored.
- Process events in order per stream; across streams, design handlers so global order doesn't matter, or read the store's global order (see `store.md` for the PostgreSQL gap).

## Handlers

- One handler per event type the projection cares about; ignore the rest.
- Handlers only write the read model: no side effects, no calls to other services, no reading other projections' tables (they're at a different point in the stream).
- Denormalise for the queries: copy the fields the screen shows, from the events, instead of joining at read time.
- A handler that fails on an event stops the projection at that position and alerts; skipping silently corrupts the read model.

## Rebuilds

Rebuilds happen: a new projection, a bug fix in a handler, a new column.

- Build into a new table or index (`order_summary_v2`) from position zero, let it catch up to live, then switch reads to it and drop the old one. Readers never see a half-built model.
- Time the rebuild on realistic volumes; batch writes and turn off per-event commits during catch-up.
- The rebuild path is a command or job the project can run, tested, not a manual procedure.

## Lag and read-your-writes

With async projections, a user who submits a form may read a model that hasn't caught up.

- Return what the command produced (the new version and data) and show it directly.
- Or have the client wait until the projection's checkpoint passes the position the command returned, with a short timeout.
- Or read the aggregate itself for that one screen.

Monitor lag (the store's head position minus each projection's checkpoint) and alert when it grows.
