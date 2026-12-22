# Checks

All against a local or disposable database.

## Apply

- **From empty:** reset the local database and apply every migration (`prisma migrate reset`, `alembic downgrade base && alembic upgrade head`, `dotnet ef database drop` then `update`, or the runner's equivalent). Ask before resetting a database that holds the user's local data.
- **On realistic data:** restore a seeded or anonymized copy at production scale where possible, apply the new migrations, and time each statement. A statement that takes seconds here takes longer under production traffic.
- **Rollback:** run the down migration where the tool has one, then apply again. Where it doesn't, write down the forward fix.

## Inspect the result

Confirm what the migration created, rather than trusting the file:

```sql
-- PostgreSQL: columns, constraints, indexes, and any invalid index left by a failed CONCURRENTLY
\d+ orders
SELECT conname, convalidated FROM pg_constraint WHERE conrelid = 'orders'::regclass;
SELECT indexrelid::regclass FROM pg_index WHERE NOT indisvalid;
```

```sql
-- MySQL
SHOW CREATE TABLE orders;
-- SQLite
.schema orders
PRAGMA foreign_key_check;
```

- Every invariant from the model is a constraint, and every `NOT VALID` constraint was validated in a later step.
- Every foreign key column and every question from the model has an index.
- The ORM agrees with the database: `prisma migrate diff` from the database to the schema is empty, `drizzle-kit check` passes, `alembic check` reports no new upgrades, or EF's `dotnet ef migrations has-pending-model-changes` reports none.

## Locks (live databases)

For each statement, write the lock it takes and whether it rewrites the table, from `live-changes.md`. In PostgreSQL, confirm by running the migration locally while a second session holds a long transaction on the table: a statement that waits there will wait in production, and `lock_timeout` must stop it.

## Review branch

When reviewing a migration someone wrote, check:

- generated drops that should be renames
- missing `CONCURRENTLY` or `ALGORITHM` clauses, and volatile defaults that rewrite
- constraints added without `NOT VALID` on large tables
- backfills inside the schema migration, or unbatched
- destructive steps without a way back
- code that still reads what the migration removes
- the deploy order: code that stops using a column or table ships, and is running everywhere, before the migration that drops or renames it; code that needs a new column ships after the migration that adds it
- missing indexes on new foreign keys

Report each as `<file>:<line>  <problem>  →  <fix>`.
