# Fixes

In rough order of how often they're the answer.

## Fewer queries

- **N+1:** a query per row of a previous result (each order's customer, each post's author). Load the related rows in one query: a join, or one `WHERE id IN (...)` / `= ANY($1)` for the whole set. ORM specifics are in `orm.md`.
- **Repeated queries** in one request: load once and pass the result down, or a request-scoped cache (React's `cache()` in server components, a DataLoader in GraphQL).
- **Chatty writes:** many single-row inserts or updates become one multi-row statement or a batch.

## Indexes

Design the index from the query, not the table:

1. Columns compared with `=` first.
2. Then one range or sort column (`created_at`), in the query's sort direction.
3. Then, optionally, the selected columns as `INCLUDE` (PostgreSQL) or trailing columns (MySQL) so the table isn't read at all.

```sql
-- WHERE customer_id = ? AND status = 'paid' ORDER BY created_at DESC LIMIT 20
CREATE INDEX CONCURRENTLY idx_orders_customer_paid
  ON orders (customer_id, created_at DESC)
  WHERE status = 'paid';
```

- **Partial indexes** (PostgreSQL, SQLite) when queries always filter on the same condition (`status = 'paid'`, `deleted_at IS NULL`).
- **Expression indexes** when the query applies a function (`lower(email)`). Only queries written with that exact expression can use it.
- **Leading wildcard searches** (`LIKE '%term%'`) can't use a B-tree. In PostgreSQL, a trigram GIN index (`pg_trgm`); otherwise full-text search.
- **Every index slows writes** and uses memory. Before adding one, check whether an existing index can be extended instead, and look for duplicates (one index that is a prefix of another) and unused ones (`measure.md`). Removing them is a fix too.
- Indexes ship as migrations through `jbf-db-schema` (`CONCURRENTLY` in PostgreSQL, `ALGORITHM=INPLACE, LOCK=NONE` in MySQL).

## Rewrites

- **Keyset pagination** instead of `OFFSET`: `OFFSET 100000` reads and discards 100,000 rows. Page by the last row's sort key:

  ```sql
  SELECT id, total, created_at FROM orders
  WHERE customer_id = $1 AND (created_at, id) < ($2, $3)
  ORDER BY created_at DESC, id DESC
  LIMIT 20;
  ```

  The tie-breaker (`id`) makes the order total; include it in the index (`(customer_id, created_at DESC, id DESC)`) or the database still sorts. MySQL often can't use an index for the row comparison; write it out instead: `WHERE customer_id = ? AND (created_at < ? OR (created_at = ? AND id < ?))`, and check the plan. Keep `OFFSET` only for small, bounded lists.
- **Select only the columns used,** especially when wide `text` or `jsonb` columns are involved.
- **No function or cast on an indexed column** in `WHERE` (`date(created_at) = ...`, `id::text = ...`); compare the column to a range or a value of its type: `created_at >= $1 AND created_at < $1 + interval '1 day'`.
- **`EXISTS`** instead of a join plus `DISTINCT` when you only need to know a related row exists.
- **Counting:** exact `count(*)` on a large table is a scan. Show "10,000+" from a `LIMIT`-ed count, or an estimate, when the exact number doesn't matter.
- **Bound every query** that a user can make grow: a `LIMIT`, a required filter, a maximum time range.

## Precomputing

When a heavy aggregate (a dashboard total, a report) is read far more often than its data changes:

- a **summary table** maintained by the write path or a scheduled job, with the refresh time stored beside it
- a **materialized view** in PostgreSQL, refreshed on a schedule with `REFRESH MATERIALIZED VIEW CONCURRENTLY` (which requires the view to have a unique index)
- a cache in the application, when staleness is acceptable (`jbf-ui-data`)

State how stale the result can be, and show that age to users (the dashboard skill's freshness rule). Pipelines into a separate warehouse are outside this skill.

## The database itself

When individual queries are fine but the database is saturated: connection counts (use a pooler such as PgBouncer, or the platform's; serverless functions especially need one), long transactions holding locks, and autovacuum falling behind on busy tables. Name these to the user; server tuning and infrastructure are outside this skill.
