# Proving a fix

## Same data, same query, several runs

- Measure before and after on the same database, with the same parameters, after `ANALYZE`.
- Run each query several times and record the median; the first run reads from disk and is slower. Note whether the numbers are warm (cached) or cold.
- Record from `EXPLAIN ANALYZE`: execution time, the costly node, rows read. For a slow path, also the query count and the total time of the request.

| Query | Before | After | Change |
|---|---|---|---|
| Orders page, customer 42 | 38 queries, 410 ms | 3 queries, 22 ms | N+1 removed, index on `(customer_id, created_at desc)` |

## The cost of a new index

- **Size:** `SELECT pg_size_pretty(pg_relation_size('idx_orders_customer_paid'));` (PostgreSQL), or in MySQL `SELECT index_name, stat_value * @@innodb_page_size AS bytes FROM mysql.innodb_index_stats WHERE database_name = DATABASE() AND table_name = 'orders' AND stat_name = 'size';`.
- **Writes:** list the tables and write paths that now update it. For write-heavy tables, time a batch of inserts or updates before and after.
- **Overlap:** check no existing index is now redundant (a prefix of the new one); propose dropping it, as its own migration.

## Did it reach production?

The index or change ships as a migration (`jbf-db-schema`). After deploy, the user can confirm with the same statistics query from `measure.md`; say which numbers to compare.

## Review branch

When reviewing queries or ORM code, check for:

- queries inside loops, and lazy-loaded relations in loops or templates
- `OFFSET` pagination on tables that grow
- unbounded queries a user can grow (no `LIMIT`, no required filter)
- functions or casts on indexed columns in `WHERE`
- `SELECT *` or full entities in lists
- string-built SQL (also a security bug)
- new filters or sorts with no matching index

Report each as `<file>:<line>  <problem>  →  <fix>`.
