# Migration tools

Every tool generates a draft. Read the SQL it produces before applying it: generated migrations drop and recreate where you meant rename, rewrite tables, or miss what the tool can't detect.

## Prisma

- Schema in `schema.prisma`; Prisma 7 configures the CLI in `prisma.config.ts` (check the CLI reference for the installed version's file name).
- `npx prisma migrate dev --name add_order_status` creates and applies a migration locally. Use `--create-only` to edit the SQL before applying (to split a step, add `CONCURRENTLY`, or write a backfill).
- `npx prisma migrate deploy` applies pending migrations in CI and production; never `migrate dev` or `db push` there.
- `npx prisma migrate diff` shows the SQL between two states without applying it.
- `npx prisma migrate resolve` marks a migration applied or rolled back after a manual fix.
- Prisma has no down migrations; the way back is a new migration.
- Renames appear as drop and add: edit the generated SQL to `RENAME`.
- In Prisma 7, `migrate dev` no longer runs `prisma generate`; run it after schema changes.
- Put `CREATE INDEX CONCURRENTLY` alone in its own migration file: a file with several statements runs as one implicit transaction on PostgreSQL, where `CONCURRENTLY` isn't allowed.

## Drizzle

- Schema in TypeScript; config in `drizzle.config.ts`.
- `npx drizzle-kit generate` writes SQL migrations from schema changes; `npx drizzle-kit migrate` applies them; `npx drizzle-kit check` checks the migration history for conflicts.
- `npx drizzle-kit push` applies the schema directly with no migration file: for prototypes and local databases only, never a deployed one.
- `generate` asks whether a changed column is a rename; answer carefully, since the wrong answer drops data.
- Drizzle v1 changed how relations are declared (`defineRelations`); follow the installed version's docs.

## Alembic (SQLAlchemy)

- `alembic revision --autogenerate -m "add order status"` drafts a migration from model changes; `alembic upgrade head` applies; `alembic downgrade -1` reverts one.
- Autogenerate can't detect renames (it writes drop and add), and misses some changes (server defaults, some constraint and type changes, depending on configuration). Review every generated file.
- `alembic upgrade head --sql` prints the SQL without connecting, for review or for running by a DBA.
- Write `downgrade()` for reversible changes.
- Non-transactional statements (`CREATE INDEX CONCURRENTLY`) go in an `op.get_context().autocommit_block()`.
- SQLite can't alter most columns; Alembic's batch mode (`with op.batch_alter_table(...)`) does the table rebuild for you.

## EF Core

- `dotnet ef migrations add AddOrderStatus` generates a migration and updates the model snapshot; `dotnet ef database update` applies locally.
- For deployed databases, generate SQL (`dotnet ef migrations script --idempotent`) for review, or a migration bundle (`dotnet ef migrations bundle`) for automation. Microsoft advises care with `Database.Migrate()` at app startup in production; follow the project if it already does this.
- Renames: EF often generates drop and add; check `Up()` and change it to `RenameColumn`.
- Raw SQL for what the API doesn't cover: `migrationBuilder.Sql(...)`, and `suppressTransaction: true` for statements that can't run in a transaction.
- `Down()` is generated; check it actually reverses `Up()`.

## Plain SQL

- Follow the project's runner and naming (a timestamp or sequence prefix: `20261222_1015_add_order_status.sql`).
- One file per change, with a matching down file if the runner uses them.
- Wrap in a transaction unless a statement can't run in one; then that statement gets its own file.

## Rules for every tool

- Never edit a migration that has run anywhere but your machine; write a new one.
- Keep the ORM's model and the database in step: after migrating, the tool's diff or check reports no changes.
- Migrations run in order on every environment; one that depends on data existing (a lookup row) inserts it itself.
- Seed data for development stays out of migrations.
