# Modules

## Divide by capability

Group code by what the business does (orders, billing, catalog, identity, notifications), not by technical kind (`controllers/`, `services/`, `models/`). A change to "how refunds work" then touches one folder. Technical folders can live inside a module.

Good module lines follow the language of the business: where the same word means different things (a "customer" to sales and to support), or where a different team or rate of change applies. Those lines are what domain-driven design calls bounded contexts; the name matters less than drawing the lines where the meaning changes. If the `domain-modeling` skill is installed, use it to settle the vocabulary.

Too many modules is as costly as too few: start with the obvious capabilities, and split a module when it has two clearly separate reasons to change.

## Public surface

Each module exposes a small surface: an `index.ts`, a package's `__init__.py` re-exports, a .NET project's `public` types, or an explicit `api/` folder. Everything else is internal. Other modules call the surface, never the internals.

- Prefer functions and plain data types over exposing the module's entities or ORM models.
- A module that needs another's data asks through its surface (`billing.getPlanFor(tenantId)`), or reacts to its events.
- Keep the surface stable; internals can change freely.

## Data ownership

Each table belongs to one module; only that module reads or writes it. Other modules go through its surface. Shared tables are where modular code turns back into a ball of mud: two modules writing `orders.status` with different rules.

- In one database this is a convention plus the boundary check (no imports of another module's repositories or schema files). PostgreSQL schemas per module (`billing.invoices`) make ownership visible.
- Joins across modules for reports are a read concern: a view or read model owned by the reporting module, or a query through the surfaces.
- Foreign keys across modules are fine in a monolith; they're the first thing to drop if the module becomes a service.

## The modular monolith

One deployable, one database, modules with enforced boundaries. It keeps function calls, local transactions, one deploy and one place to debug, and still lets teams own modules. It's the default for most products, and the best starting point for a later split, because the module lines are already tested.

Cross-module work in a monolith:

- **Synchronous:** call the other module's surface in the same transaction when both changes must commit together.
- **Decoupled:** publish an in-process event after commit (or through an outbox table, `jbf-arch-distributed`) when the other module only reacts.

## Shared code

A `shared` or `common` module holds only things with no business meaning: utilities, the logger, the database connection. Business concepts used by several modules (money, tenant ID) live in a small kernel module that changes rarely. A growing `shared` folder is a sign of a missing module.

## Monorepos and packages

In a workspace (pnpm, npm or Yarn workspaces, Nx, Turborepo, a .NET solution, a uv workspace), modules can be packages, which makes the public surface the package's exports and the dependency list its manifest. That's stronger than folders, at the cost of build setup; use it when the repo already works that way or several deployables share modules.
