# Changing a live database

A live database has traffic during the migration and, for a while, two versions of the app: the old code still running and the new code starting. Every step must work with both.

## Expand and contract

Breaking changes (rename, type change, split, making a column required) become several deploys:

1. **Expand:** add the new structure alongside the old (a new column, table or index). Nothing reads it yet.
2. **Dual write:** deploy code that writes both old and new.
3. **Backfill:** copy existing data into the new structure in batches.
4. **Switch reads:** deploy code that reads the new structure.
5. **Contract:** once no running code uses the old structure, drop it in a later migration.

Example, renaming `orders.state` to `orders.status`: add `status`; write both; backfill; read `status`; stop writing `state`; drop `state`. Write the steps and their deploy order into the reply; each is its own migration and release.

Changes that don't break running code (adding a nullable column, a new table, a new index) need only the expand step. Dropping a column needs the code to stop using it first (and, for ORMs that select every mapped column, to stop mapping it).

## PostgreSQL

Most `ALTER TABLE` forms take an `ACCESS EXCLUSIVE` lock, which blocks reads and writes. Worse, while a statement waits for its lock, every query behind it waits too. Set a lock timeout at the start of each migration so a blocked migration fails fast instead of queueing the whole app:

```sql
SET lock_timeout = '5s';
SET statement_timeout = '15min';   -- for the migration session only
```

Retry a migration that timed out, at a quieter moment.

| Change | Safe way |
|---|---|
| Add a nullable column, or one with a constant default | Direct: no table rewrite. A volatile default (`now()`, `gen_random_uuid()`) rewrites the table; add the column without it, set the default for new rows, then backfill existing rows in batches (below). |
| Add an index | `CREATE INDEX CONCURRENTLY`, alone, outside a transaction. If it fails, it leaves an invalid index: drop it and retry. |
| Add a foreign key | `ADD CONSTRAINT ... FOREIGN KEY ... NOT VALID`, then `VALIDATE CONSTRAINT` in a separate step (the validation doesn't block writes). |
| Add a `CHECK` | `NOT VALID`, then `VALIDATE CONSTRAINT`. |
| Make a column `NOT NULL` | PostgreSQL 18+: add the not-null constraint `NOT VALID`, then validate. Older: add `CHECK (col IS NOT NULL) NOT VALID`, validate it, then `SET NOT NULL` (which uses the valid check instead of scanning), then drop the check. |
| Add a unique constraint | `CREATE UNIQUE INDEX CONCURRENTLY`, then `ADD CONSTRAINT ... UNIQUE USING INDEX`. |
| Change a column type | Usually a rewrite: expand and contract with a new column. Some changes don't rewrite (increasing a `varchar` length, `varchar` to `text`); check the docs for the specific change. |
| Rename a column or table | Fast, but breaks running code: expand and contract, or a view for the transition. |
| Drop a column | Fast; only after no code reads or writes it. |

## MySQL (InnoDB)

Online DDL decides how each change runs. State the algorithm so MySQL refuses instead of silently copying the table:

```sql
ALTER TABLE orders ADD COLUMN status VARCHAR(20) NULL, ALGORITHM=INSTANT;
ALTER TABLE orders ADD INDEX idx_orders_customer (customer_id), ALGORITHM=INPLACE, LOCK=NONE;
```

- `INSTANT` covers adding and dropping columns and some default changes in recent versions; `INPLACE` covers adding secondary indexes without blocking writes; anything else may copy the table and block.
- Changing a column's type, or primary key changes, usually need a table copy. For large tables use an online schema change tool the team runs (gh-ost, pt-online-schema-change), or expand and contract.
- Every DDL statement needs a brief metadata lock; a long-running transaction holding the table blocks it and everything behind it. Set `lock_wait_timeout` low for the migration session.
- DDL in MySQL commits implicitly; a failed multi-statement migration can't roll back. One statement per migration where the tool allows.

## SQLite

- `ALTER TABLE` supports renaming tables and columns, adding columns, dropping columns, and, in recent versions, setting or dropping `NOT NULL`. Check the installed version's docs.
- Anything else (changing a type, adding a constraint, changing a key) uses the table rebuild in the SQLite `ALTER TABLE` docs: create the new table, copy, drop the old, rename, recreate indexes and triggers, with foreign keys off and checked afterwards. Alembic's batch mode and Drizzle do this for you; read what they generate.
- SQLite has one writer at a time; a long rebuild blocks all writes. Run it when the app can pause writes, and use WAL mode so readers continue.

## Backfills

- Separate from the schema change, and never one `UPDATE` over the whole table: it holds locks for the whole run and builds up a huge transaction.
- Batch by primary key ranges, committing each batch:

  ```sql
  UPDATE orders SET status = state
  WHERE id >= :start AND id < :start + 5000 AND status IS NULL;
  ```

  Loop in a script or job until no rows change, with a short pause between batches if replicas lag.
- Make it rerunnable: the `status IS NULL` condition means a restart picks up where it stopped.
- Check the result: count rows still missing the new value.

## Destructive steps

Before dropping a column or table, or deleting data:

- confirm no code reads it (search, and the ORM mapping)
- confirm a recent backup exists, or copy the data to an archive table first
- write the way back: a down migration, restoring from the archive, or a forward fix

Tell the user each destructive step before it ships.
