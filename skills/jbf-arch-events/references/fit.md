# When event sourcing fits

## Requirements it answers

- **History is the product:** ledgers, account balances, inventory movements, claims and cases, where "how did we get here" must be answerable and can't drift from the state.
- **Temporal queries:** what the state was at a past moment, or what was known then.
- **New views of the past:** building a read model nobody planned for, from all history.
- **A domain already described as events** by its experts (bookings made, changed, cancelled; shipments picked, packed, sent).

If none of these applies, the lighter options below are better.

## Lighter options

| Need | Lighter answer |
|---|---|
| who changed what, when | an audit table written in the same transaction, or system-versioned temporal tables where the database has them (SQL Server, MariaDB) |
| other services react to changes | a state table plus an outbox (`jbf-arch-distributed`) |
| fast or denormalised reads | a read model table or a materialised view, updated from the outbox or in the same transaction |
| reads and writes scale differently | read replicas, caching, or CQRS without event sourcing |
| an undo or version history for documents | a versions table |

## CQRS without event sourcing

Commands go through the domain model and write normal tables; queries read a model shaped for each screen (a view, a denormalised table, a search index) fed by the outbox or updated in the same transaction. It answers most "read side is slow or complex" problems without changing how the truth is stored. Even simpler: query handlers that read with plain SQL while commands use the domain model, against the same tables.

## Costs to state

- **Every read is a projection.** Lists, search and reports need read models, each with a checkpoint, lag, and a rebuild path.
- **Eventual consistency** between a write and its async read models, which the UI must handle.
- **Event versioning forever:** every event type ever written must stay readable, through upcasters.
- **Deletion is hard** in an append-only log (`events.md`).
- **Fewer people know it;** debugging means reading streams; tooling is thinner than for tables.
- **Not all-or-nothing:** event-source the one aggregate that needs it and keep the rest in tables.

Write the recommendation as: the requirement, the lighter option considered, why it does or doesn't meet the requirement, and the costs accepted. The user decides.
