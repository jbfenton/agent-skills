---
name: jbf-db-schema
description: Designs relational tables from the questions the app asks (types, keys, constraints and indexes that keep bad data out) and changes existing schemas as migrations that are safe on a live database, with the lock each statement takes and the deploy order for multi-step changes. Covers PostgreSQL, MySQL and SQLite with Prisma, Drizzle, Alembic, EF Core or plain SQL. Use when designing tables or a data model, adding, renaming or dropping columns, tables or indexes, writing or reviewing a migration, backfilling data, or when a migration locked or broke production.
---

# Database schema

A schema is the app's **invariants** written where they can't be skipped: every rule the data must obey that the database can enforce (not null, unique, references, ranges, allowed values) is a constraint, not a hope in application code. On a database that's already deployed, every change is a **migration** that runs while traffic flows and while old and new code both run.

**The project wins.** Use its database, ORM, migration tool and folder, naming conventions and existing patterns (keys, timestamps, soft deletes). Facts about a version come from its docs; detect the installed versions rather than assuming them.

## 1. Find what's already true

Read the schema files, migration folder, ORM config and deploy scripts, and list:

- the database engine and version, from the Docker image, hosting config or ORM config; or `select version();` (`select sqlite_version();`) once the connection check below passes
- the ORM or query builder, the migration tool, and where migrations live
- naming: table and column case, key style (identity, UUID), timestamp columns, how enums and soft deletes are done
- how migrations run: by hand, in CI, at app startup, in a release step, and whether code deploys before or after them
- whether the database is **live** (deployed with data or traffic), and how big the affected tables are, if the user knows

Then classify the request:

- **Design:** new tables or a new data model. Steps 2–5.
- **Change:** alter existing tables. Steps 2–5; on a live database, step 3 follows `references/live-changes.md`.
- **Review:** check a migration or schema someone wrote. Run step 5's review against it and report each finding with its line and fix.

This step is done when the engine, version, tool and the live status are listed.

**Before running anything,** resolve the connection the tool will use (`DATABASE_URL`, the ORM config, `.env` files, the shell environment) and name its host and database in your notes. Continue only when it is clearly local or disposable (`localhost`, a Docker container, a database branch or scratch database made for this). A hosted, shared or unknown host means stop and ask; `.env` files often point at real databases.

## 2. Model

Follow `references/modeling.md`: list the questions the app will ask of the data (the queries, with their filters and sort orders), the entities and relationships, and the invariants. Then choose types, keys, constraints and indexes from `references/types.md`, with the differences for the project's engine.

For a Design, show the user the tables and the invariants before writing migrations. For a Change, write down what changes and what reads or writes the affected columns today (search the code).

## 3. Write the migration

Use the project's tool, following `references/migrations.md`, and read the SQL it generates; a generated migration is a draft. On a live database, split the change into safe steps with `references/live-changes.md` and write down the deploy order: which migration runs, which code ships, in what order.

- One logical change per migration, with a name that says what it does.
- Data changes (backfills) run in batches, separately from the schema change.
- Every destructive step (drop, type change that loses data, delete) is named in the reply, with how to get the data back: a down migration, a backup, or a forward fix.

## 4. Apply locally

Run migrations only against a local or disposable database: the project's dev database, Docker, or a database branch. Never run them against production or shared staging; deployment applies them there.

- Apply all migrations to an empty database.
- Apply the new ones to a database with realistic data (a seeded or anonymized copy) and time each statement.
- Roll back where the tool supports it, then apply again.

If there's no local database to use, stop and tell the user the migration can't be proven yet. Ask whether to start one (Docker, the dev setup) or finish unverified.

## 5. Check

Follow `references/checks.md`: the schema after migrating matches the model (constraints and indexes exist), the ORM's schema and the database agree, the generated SQL takes the locks the plan expected, and the app's tests pass.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (Design, Change or Review), the engine and version, the tool, and whether the database is live
- the model: tables, keys, invariants and the queries they serve
- the migration SQL, and for a live database the lock each statement takes and the deploy order
- each destructive step and its way back
- the local apply, timing, rollback and check results

A migration that was never applied to a local database isn't finished.
