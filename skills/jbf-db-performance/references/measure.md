# Measuring

## Realistic data

Plans depend on table sizes and value distributions. A query that's instant on 50 rows can scan millions in production.

Load generated data into a **scratch database** made for the measurement (`createdb perf_scratch`, then apply the migrations to it), never into the user's dev database, and drop it when done.

- Use a seeded or anonymized copy at production scale when the project has one.
- Otherwise, generate data at the size the user reports, with realistic skew (a few customers with many orders, most with few). In PostgreSQL, `generate_series` makes this fast:

  ```sql
  INSERT INTO orders (customer_id, status, created_at)
  SELECT (random() ^ 3 * 10000)::int + 1,
         (ARRAY['paid','pending','cancelled'])[1 + (random() * 2)::int],
         now() - random() * interval '2 years'
  FROM generate_series(1, 2000000);
  ANALYZE orders;
  ```

- Update statistics after loading (`ANALYZE` in PostgreSQL and SQLite, `ANALYZE TABLE` in MySQL).

## Query statistics (load)

### PostgreSQL

`pg_stat_statements` must be preloaded. Locally: add `shared_preload_libraries = 'pg_stat_statements'` to `postgresql.conf` (or start the server with `-c shared_preload_libraries=pg_stat_statements`), restart, then `CREATE EXTENSION pg_stat_statements;`. Hosted providers usually enable it through their own settings or have it on already. Then:

```sql
SELECT calls, round(total_exec_time) AS total_ms, round(mean_exec_time::numeric, 1) AS mean_ms,
       rows, left(query, 120) AS query
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 20;
```

Total time finds what costs the database most; mean time finds what users wait on. Reset with `pg_stat_statements_reset()` before a measured run (locally).

Useful alongside:

- `pg_stat_user_tables`: tables with high `seq_scan` and `seq_tup_read` are being scanned.
- `pg_stat_user_indexes`: indexes with `idx_scan = 0` since the last reset may be unused.
- `log_min_duration_statement` logs every query slower than a threshold.

### MySQL

```sql
SELECT COUNT_STAR AS calls, ROUND(SUM_TIMER_WAIT / 1e9) AS total_ms,
       ROUND(AVG_TIMER_WAIT / 1e9, 1) AS mean_ms, LEFT(DIGEST_TEXT, 120) AS query
FROM performance_schema.events_statements_summary_by_digest
ORDER BY SUM_TIMER_WAIT DESC
LIMIT 20;
```

The `sys` schema has ready-made views (`sys.statements_with_runtimes_in_95th_percentile`, `sys.statements_with_full_table_scans`). The slow query log (`slow_query_log`, `long_query_time`) records individual slow statements.

### SQLite

No built-in statistics. Time queries in the application, or with `.timer on` in the `sqlite3` shell.

## Query logging (slow path)

Turn on the ORM's query log locally (`orm.md`), exercise the slow path once, and count:

- **how many queries** it runs; dozens of near-identical ones with different IDs is an N+1
- **the slowest few**, with their parameters, to reproduce them in `EXPLAIN`
- **repeated identical queries** in one request, which a single load or a request-level cache removes

APM traces (OpenTelemetry, Sentry, Datadog) show the same per request in production, if the user can share them.
