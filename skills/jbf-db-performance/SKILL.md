---
name: jbf-db-performance
description: Finds and fixes slow database queries by measuring which queries cost the most, reading their plans on realistic data, fixing the biggest cost first (an index, a rewrite, removing an N+1, keyset pagination, a summary table) and proving each fix with before and after numbers. Covers PostgreSQL, MySQL and SQLite with Prisma, Drizzle, SQLAlchemy, EF Core or raw SQL. Use when an endpoint, page, job or report is slow because of the database, when the database is under load, when deciding what to index, or when reviewing queries or ORM code for performance.
---

# Database performance

Database speed work is **measure, fix, prove**: find the queries that cost the most in total, read their plans, change one thing, and measure again on the same data. An index added on a hunch, or a plan read on an empty table, proves nothing.

**The project wins.** Use its database, ORM, query logging, monitoring and migration tool. New indexes ship as migrations through the `jbf-db-schema` skill, with its live-change rules.

## 1. Find what's already true

List:

- the engine and version, the ORM, and where queries are built
- what's slow, in the user's words, with a number if they have one ("the orders page takes 4s")
- what measurement exists: query statistics (`pg_stat_statements`, MySQL's performance schema), slow query logs, APM traces, ORM query logging
- the data size of the tables involved, and whether a local database with realistic data exists

Then classify the request:

- **Slow path:** one endpoint, page, job or report. Measure that path's queries.
- **Load:** the database is busy overall. Measure across all queries by total time.
- **Review:** check queries or ORM code before they ship. Read them against `references/fixes.md` and `references/orm.md`, and report findings with lines and fixes.

This step is done when the slow thing, the measurement available and the data size are listed.

**Before running anything,** resolve the connection the tool will use (`DATABASE_URL`, the ORM config, `.env` files, the shell environment) and name its host and database in your notes. Continue only when it is clearly local or disposable (`localhost`, a Docker container, a database branch or scratch database made for this). A hosted, shared or unknown host means stop and ask; `.env` files often point at real databases.

## 2. Measure

Follow `references/measure.md`:

- **Slow path:** log every query the path runs, with timings and the count. More than a handful of near-identical queries is an N+1.
- **Load:** the top queries by total time (calls × mean), then by mean time.

Production statistics are read only, through what the user provides or a read replica, after asking: give the user the exact read-only query to run (from `references/measure.md`) and ask them to paste the output. Reproduce locally on data at a realistic size; seed it if needed.

This step is done when there's a ranked list of queries with their time and call counts.

## 3. Read the plans

For each of the top queries, read its plan on realistic data with `references/plans.md`. Write down the most expensive node and why: a full scan of a large table, estimates far from actuals, a sort spilling to disk, a nested loop over many rows.

`EXPLAIN ANALYZE` runs the query. Run it only on a local or disposable database, and wrap writes in a transaction you roll back.

## 4. Fix

Pick from `references/fixes.md` (and `references/orm.md` for ORM code), biggest cost first, **one change at a time**:

- remove repeated queries (N+1, the same query per request)
- an index that matches the query's filters and sort
- a rewrite: keyset pagination, an `EXISTS` instead of a join plus distinct, fewer columns, no function on an indexed column
- batching writes
- a summary table or materialized view for heavy aggregates read often

## 5. Prove

Follow `references/checks.md`: rerun the same measurement on the same data after each change, and record before and after. For a new index, record its size and the write cost on the tables it slows.

Keep a change only if it helped. Stop when the target is met, the top query is no longer the database's problem, or after two fix rounds; then list what is still slow and why.

## Done

The final reply is the evidence. It contains:

- the branch (Slow path, Load or Review), the engine, and the data size measured on
- the ranked queries from step 2, with times and counts
- for each fix: the query, the plan's costly node before, the change, and the time before and after
- each index added: its definition, size, and the writes it affects, shipped as a migration
- what is still slow, and anything handed elsewhere (caching in `jbf-ui-data`, frontend speed in `jbf-ui-performance`)

A fix without a before and after number on the same data isn't finished.
