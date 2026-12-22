# ORMs: logging and N+1

Check each API against the installed version's docs.

## Prisma

- **Log queries:** `new PrismaClient({ log: ['query'] })`, or `log: [{ emit: 'event', level: 'query' }]` with `prisma.$on('query', e => ...)` to print `e.query`, `e.params` and `e.duration`.
- **N+1:** a `findUnique` or `findMany` inside a loop. Load relations in the parent query with `include` or a nested `select`; Prisma batches them, and can load them with a join depending on the relation load strategy (check the docs for the current option).
- **Fewer columns:** `select` only the fields used, especially in lists.
- **Pagination:** cursor-based with `cursor`, `skip: 1` and `take`, ordered by a unique field.
- **Raw SQL** when the generated query can't be made efficient: `prisma.$queryRaw` with tagged-template parameters (never string concatenation), or TypedSQL.

## Drizzle

- **Log queries:** `drizzle(client, { logger: true })`, or a custom logger.
- **N+1:** queries in a loop. Use relational queries (`db.query.orders.findMany({ with: { customer: true } })`), which build one query, or an explicit join, or one query with `inArray(table.id, ids)`.
- **Fewer columns:** `columns: { id: true, total: true }` in relational queries, or name them in `select({...})`.
- Drizzle's SQL is close to what you write, so the plan is easy to trace; use `.toSQL()` to see it.

## SQLAlchemy

- **Log queries:** `create_engine(url, echo=True)`, or the `sqlalchemy.engine` logger at `INFO`.
- **N+1:** lazy loading, where touching `order.customer` issues a query per row. Load eagerly on the query: `selectinload(Order.lines)` for collections (one extra `IN` query), `joinedload(Order.customer)` for single related rows. Set `lazy="raise"` on relationships in code where accidental lazy loads should fail loudly; with async sessions, lazy loads fail anyway.
- **Fewer columns:** `load_only(...)` or select the columns directly.
- **Bulk writes:** `session.execute(insert(Order), [rows...])` rather than adding objects one by one in a loop.

## EF Core

- **Log queries:** `optionsBuilder.LogTo(Console.WriteLine, LogLevel.Information)`, with `EnableSensitiveDataLogging()` locally to see parameter values.
- **N+1:** lazy-loading proxies, or a query inside a `foreach`. Load with `Include(o => o.Lines)`, or project to exactly what's needed with `Select(o => new { ... })`, which also selects fewer columns.
- **Cartesian explosion:** several collection `Include`s in one query multiply rows; `AsSplitQuery()` loads each collection separately.
- **Read-only queries:** `AsNoTracking()` skips change tracking.
- **Bulk writes:** `ExecuteUpdate` and `ExecuteDelete` run one statement instead of loading entities.
- See the generated SQL with `ToQueryString()`.

## Raw SQL and query builders

Count queries per request with the driver's logging or a wrapper, and use parameters (`$1`, `?`) always. A loop of queries becomes one query with `= ANY($1)` (PostgreSQL) or `IN (...)` built with the builder's array support.
