# Reading plans

`EXPLAIN` shows the planner's guess; `EXPLAIN ANALYZE` runs the query and shows what happened. Run `ANALYZE` only on a local or disposable database. For writes, wrap it: `BEGIN; EXPLAIN ANALYZE UPDATE ...; ROLLBACK;`.

## PostgreSQL

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, total FROM orders
WHERE customer_id = 42 ORDER BY created_at DESC LIMIT 20;
```

(PostgreSQL 18+ includes buffers with `ANALYZE` by default.) Read from the most indented node outwards; each node shows estimated rows, actual rows, actual time and loops.

| In the plan | Means | Usual fix |
|---|---|---|
| `Seq Scan` on a large table returning few rows | No usable index for the filter | An index on the filter columns |
| `Rows Removed by Filter` much larger than rows kept | The index covers only part of the filter | Extend the index, or a partial index |
| `Sort` with `external merge Disk` | The sort spilled to disk | An index in the sort order, or fewer rows before sorting |
| Estimated rows far from actual (10× or more) | Stale or insufficient statistics, or correlated columns | `ANALYZE`; extended statistics (`CREATE STATISTICS`) for correlated columns |
| `Nested Loop` with a high `loops` count on the inner side | The inner side runs once per outer row | An index on the inner join key, or a different join |
| `Index Scan` with many `Heap Fetches` where `Index Only Scan` was possible | The table is read for every row | A covering index (`INCLUDE`), and vacuum to keep the visibility map current |
| `Bitmap Heap Scan` with `Recheck Cond` and lossy blocks | Many matches, low `work_mem` | Usually fine; check if it dominates |
| High `shared read` buffers | Data not in memory | Fewer rows touched, or a smaller index |

Time spent per node is `actual time × loops`. Fix the node with the most total time, not the first one you see.

## MySQL

```sql
EXPLAIN ANALYZE SELECT ...;        -- runs it, tree output with actual times (check the installed version supports the statement type; for a write, explain the SELECT with its WHERE clause)
EXPLAIN FORMAT=TREE SELECT ...;    -- the plan without running
```

In the classic `EXPLAIN` table: `type = ALL` is a full scan; `key` is the index used (null means none); `rows` is the estimate; `Extra` showing `Using filesort` or `Using temporary` marks sorts and temporary tables to look at, and `Using index` means a covering index.

## SQLite

```sql
EXPLAIN QUERY PLAN SELECT ...;
```

`SCAN orders` is a full scan; `SEARCH orders USING INDEX idx_orders_customer (customer_id=?)` uses an index; `USE TEMP B-TREE FOR ORDER BY` is a sort an index could avoid.

## From the ORM to the plan

Copy the SQL and parameters from the ORM's query log (`orm.md`), substitute the parameters, and explain that exact statement. ORMs often generate different SQL from what you'd write by hand, and the plan for the real statement is the one that matters.
