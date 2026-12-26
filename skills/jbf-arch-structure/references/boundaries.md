# Enforcing boundaries

A boundary is real when a forbidden import fails the build. Use the tool the project already has; otherwise the first that fits its stack. Wire it into the existing `lint` or `test` command so it runs in CI without extra setup.

Checked on 2026-12-23. Check the installed version's docs for exact options.

## TypeScript and JavaScript

**dependency-cruiser:** rules in `.dependency-cruiser.js` (or `.cjs`, `.mjs`, `.json`); `npx dependency-cruiser --init` generates a starting config, including a rule against circular dependencies. Run `npx dependency-cruiser src` (it finds the config) or pass `--config <file>`.

```js
// .dependency-cruiser.js
module.exports = {
  forbidden: [
    { name: "no-cycles", severity: "error", from: {}, to: { circular: true } },
    { name: "no-reaching-into-modules", severity: "error",
      comment: "Import another module only through its index",
      from: { path: "^src/modules/([^/]+)/" },
      to: { path: "^src/modules/[^/]+/(?!index\\.ts$)", pathNot: "^src/modules/$1/" } }, // $1: the importer's own module
    { name: "domain-is-pure", severity: "error",
      from: { path: "/domain/" },
      to: { path: "(/adapters/|/http\\.ts$|node_modules/(express|fastify|@prisma|drizzle-orm)/)" } },
  ],
};
```

**eslint-plugin-boundaries** (v6 and later name the main rule `boundaries/dependencies`; earlier versions call it `boundaries/element-types`): declare element types in `settings["boundaries/elements"]` (module, domain, adapter, app) by path pattern, then allow dependencies between types. Errors appear in the editor as well as in CI.

**Nx:** tag projects (`scope:billing`, `type:domain`) and set `depConstraints` in the `@nx/enforce-module-boundaries` lint rule (`sourceTag` → `onlyDependOnLibsWithTags`). Untagged projects can't depend on anything unless a constraint allows `*`.

**Turborepo:** `turbo boundaries` reports imports outside a package's folder and imports of packages missing from its `package.json`, and supports tags with allow and deny lists. It's marked experimental; pair it with a lint rule for rules inside a package.

**Packages as modules:** with workspace packages, the manifest's dependencies and the `exports` field already enforce much of the surface; a deep import fails to resolve.

## Python

**import-linter:** contracts in `.importlinter` (or the project's existing config file), run with `lint-imports`.

```ini
[importlinter]
root_package = app

[importlinter:contract:billing-internals]
name = Other modules use billing only through its package surface
type = forbidden
source_modules =
    app.orders
    app.catalog
forbidden_modules =
    app.billing.domain
    app.billing.application
    app.billing.adapters

[importlinter:contract:notifications-independent]
name = Notifications and catalog never import each other
type = independence
modules =
    app.notifications
    app.catalog

[importlinter:contract:layers]
name = Billing layers
type = layers
layers =
    app.billing.http
    app.billing.application
    app.billing.domain
```

A `forbidden` contract per module keeps others out of its internals while allowing its surface (the package's `__init__.py`); `independence` forbids every import between the listed modules, for modules that only talk through events. Contract types also include `protected` and acyclic siblings. An independence contract with allowed exceptions (`ignore_imports`) records known violations while they're removed. Add `lint-imports` to the lint step.

## .NET

- **Projects as boundaries:** a project per module or layer, with `ProjectReference`s only in the allowed directions; the compiler enforces it. `internal` hides module internals; `InternalsVisibleTo` only for test projects.
- **Architecture tests** in the test suite for rules inside a project: NetArchTest.Rules (`Types.InAssembly(typeof(Invoice).Assembly).That().ResideInNamespace("Billing.Domain").ShouldNot().HaveDependencyOn("Microsoft.EntityFrameworkCore").GetResult().IsSuccessful`) or ArchUnitNET (`TngTech.ArchUnitNET` with its xUnit or NUnit package).

## Starting on existing code

Run the tool in report mode first and save the violations. Encode the target rules, list the current violations as known exceptions (dependency-cruiser: `npx dependency-cruiser src --baseline` writes `.dependency-cruiser-known-violations.json`, and `--ignore-known` skips them in later runs; import-linter's `ignore_imports`, a lint suppression list), and fail only on new ones. Each reorganising step removes some exceptions.
