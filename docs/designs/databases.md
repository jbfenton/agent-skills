# Design: database skills

Status: built in `skills/jbf-db-schema/` and `skills/jbf-db-performance/` (2026-12-22). Checked against the official docs that day: PostgreSQL 19 (18 added `uuidv7()`, virtual generated columns as the default, `NOT VALID` for NOT NULL, and BUFFERS by default in `EXPLAIN ANALYZE`), MySQL 9.7 LTS (8.4 the previous LTS), SQLite 3.55, Prisma 7, Drizzle Kit (v1 in beta), Alembic 1.20 with SQLAlchemy 2.1, EF Core 11. Version numbers aren't written into the skills; they detect the installed versions.

This covers the relational database behind an application: designing its tables, changing them safely once they hold data and serve traffic, and finding and fixing slow queries. It proposes **two skills**, `jbf-db-schema` and `jbf-db-performance`, in a new `jbf-db-` area. PostgreSQL gets first-class detail, with the differences for MySQL and SQLite; the migration tools covered are Prisma, Drizzle, Alembic, EF Core and plain SQL.

## The jobs

### `jbf-db-schema`: tables that hold up, and changes that don't take the app down

When an agent designs tables or changes a schema, it models the data from the questions the app asks, picks types, keys and constraints that make bad data impossible, and ships each change as a migration that is safe to run against a live database while the old and new code both run.

It prevents these failures:

- **Weak types and missing constraints:** money in floats, timestamps without time zones, nullable columns that are never null, statuses as free text, no foreign keys, so bad data gets in and stays.
- **Missing indexes on foreign keys** and the columns every query filters on.
- **Locking migrations:** adding an index without `CONCURRENTLY`, rewriting a large table, or a long `UPDATE` in one transaction, blocking every request for minutes.
- **Breaking deploys:** renaming or dropping a column the running code still reads, because code and schema changed in one step.
- **Hand-edited schemas:** changes applied by hand in one environment and missing from the migration history.
- **Unrecoverable changes:** a destructive migration with no backup, no way back, and no check of what it deleted.

### `jbf-db-performance`: slow queries found by measurement and fixed in order of impact

When a page or endpoint is slow, or the database is under load, the agent finds the queries that cost the most, reads their plans, fixes the biggest cost first (an index, a rewrite, removing an N+1, a summary table), and proves each fix with before and after numbers.

It prevents these failures:

- **Guessing:** adding indexes by intuition instead of from plans and query statistics.
- **N+1 queries** from ORMs and loops, invisible until production data.
- **Offset pagination** and unbounded queries that grow with the table.
- **Index sprawl:** duplicate and unused indexes that slow every write.
- **Plans tested on empty tables,** where every plan looks fast.
- **Expensive dashboards and reports** re-running heavy aggregates on every view (the handoff from `jbf-ui-dashboard`).

## Where they sit

| Concern | Owner |
|---|---|
| Loading data into React and Next.js, caching, server/client boundary | `jbf-ui-data` |
| Frontend speed: rendering, bundles, Core Web Vitals | `jbf-ui-performance` |
| Dashboard metric definitions; asking for pre-aggregation | `jbf-ui-dashboard` |
| **Tables, types, constraints, indexes for correctness, migrations** | **`jbf-db-schema`** |
| **Slow queries, plans, indexes for speed, N+1, pagination, summary tables, connection pooling** | **`jbf-db-performance`** |
| API design on top of the data | Backend: APIs group |
| Event sourcing, CQRS and read models | Backend: Architecture group |
| Warehouses and pipelines | Backend: Data engineering group |
| Backups, replicas, failover, database servers | Infrastructure groups |

## Proposed shape

```
skills/jbf-db-schema/
├── SKILL.md
└── references/
    ├── modeling.md     # from the app's questions to tables: entities, relationships, normalization, when to denormalize, JSON columns
    ├── types.md        # types, keys, constraints and index types for PostgreSQL, with the MySQL and SQLite differences
    ├── migrations.md   # Prisma, Drizzle, Alembic, EF Core and plain SQL: generating, reviewing and applying migrations
    ├── live-changes.md # expand and contract; PostgreSQL locks and lock_timeout, CONCURRENTLY, NOT VALID; MySQL online DDL; SQLite table rebuilds
    └── checks.md       # apply to a fresh and a copied database, roll back, lint, verify constraints and indexes exist
skills/jbf-db-performance/
├── SKILL.md
└── references/
    ├── measure.md      # pg_stat_statements, slow query logs, ORM query logging, finding N+1, realistic data
    ├── plans.md        # reading EXPLAIN (ANALYZE, BUFFERS): scans, joins, estimates versus actuals, what each signals
    ├── fixes.md        # indexes (composite order, partial, covering, expression), rewrites, keyset pagination, batching, summary tables and materialized views
    ├── orm.md          # query logging and N+1 fixes in Prisma, Drizzle, SQLAlchemy and EF Core
    └── checks.md       # before and after timings on the same data, write cost of new indexes, unused and duplicate indexes
```

### `jbf-db-schema` steps

1. **Find what's already true.** The database and version, the ORM or query builder, the migration tool and folder, naming conventions, how migrations run in deploys, and whether the database is live with traffic.
2. **Classify:** Design (new tables) or Change (alter existing ones). A Change on a live database follows `live-changes.md`.
3. **Model** from the questions the app asks: entities, relationships, the queries each table serves, and the invariants constraints should enforce.
4. **Write the migration** with the project's tool; read the SQL it generates.
5. **Check** against a local database: apply from scratch, apply on a copy with realistic data and time it, roll back or write the forward fix, and confirm every constraint and index exists.

**Done** when the reply shows the model, the migration SQL, the lock each statement takes on a live table, the check results, and the deploy order for multi-step changes.

### `jbf-db-performance` steps

1. **Find what's already true.** The database and version, the ORM, query logging and statistics available, the slow page or endpoint, and the data size.
2. **Measure:** the slowest and most frequent queries, by total time, from statistics or logs; N+1 patterns from query counts per request.
3. **Read the plans** of the top queries on realistic data.
4. **Fix** the biggest cost first, one change at a time.
5. **Prove** each fix with before and after numbers on the same data, and the write cost of any new index.

**Done** when the reply lists the queries measured, each fix with its before and after numbers, and any index added with its size and the writes it affects.

## Out of scope

- NoSQL stores (MongoDB, DynamoDB), search engines and vector databases (AI features group).
- Database operations: backups, replication, failover, upgrades of the server, tuning server settings.
- Moving between database engines.

## Decisions

Taken on 2026-12-22.

1. **Stack.** PostgreSQL, MySQL and SQLite; Prisma, Drizzle, SQLAlchemy with Alembic, and EF Core. PostgreSQL in depth, with MySQL and SQLite differences wherever they change the answer.
2. **How to split.** Two skills: schema (design and migrations together) and performance.
3. **Names and area.** A new `jbf-db-` area.
4. **Live changes by default.** Any deployed database follows the expand-and-contract and locking rules.
5. **Where the agent runs things.** Migrations and `EXPLAIN ANALYZE` only against a local or disposable database; production read only, through statistics the user provides or a replica, after asking.
6. **Down migrations.** Follow the tool; destructive changes state that the way back is a backup or a forward fix.
7. **Versions.** Detect the installed versions; facts checked against the official docs on 2026-12-22.
