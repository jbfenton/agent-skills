# Enforcement

## One policy layer

All decisions go through one module with one question: `can(caller, action, resource) → allow | deny`. Handlers, background jobs, webhooks that act for a user, GraphQL resolvers and admin tools all call it. Scattered `if (user.role === …)` checks drift apart and get missed on the next endpoint.

```ts
// policy.ts
export function can(caller: Caller, action: Action, resource: Resource): boolean {
  if (resource.tenantId !== caller.tenantId) return false;                  // never cross tenants
  switch (action) {
    case "invoice:read":    return hasPermission(caller, "invoice:read");
    case "invoice:approve": return hasPermission(caller, "invoice:approve")
                              && resource.createdBy !== caller.userId        // no self-approval
                              && resource.amountMinor < 1_000_000;
    // …
    default:                return false;                                  // unknown action: deny
  }
}
```

Use the project's library if it has one (CASL in Node, Casbin, Oso, NestJS guards, ASP.NET Core authorization policies and `IAuthorizationHandler` with resource-based `AuthorizeAsync`, a FastAPI dependency). The shape is the same: one place that knows the rules, called with the resource.

**Deny by default:** an action the policy doesn't know is denied, and a route without an explicit policy fails a test (see `checks.md`).

## Load scoped, then check

Every handler that touches a resource:

1. Loads it **scoped to the caller's tenant** in the query (`WHERE id = $1 AND tenant_id = $2`). Not found in the tenant means `404`, the same response as not existing.
2. Asks the policy for the action. Denied: `404` if the caller can't see the resource at all, `403` if they can see it but not do this.
3. Acts.

Route-level checks ("must be signed in", "must be admin") are a first filter, not the check. The check needs the resource.

## Lists and search

Filter in the query: the tenant, plus ownership or sharing conditions, so the database returns only what the caller may see. Filtering after loading breaks pagination (pages come back short), leaks counts, and is slow. Totals, exports, search indexes, autocomplete and aggregates follow the same scoping; a search index needs the tenant (and sharing) as indexed fields.

## Scoping helpers

Make the scoped query the easy path:

- a repository or query helper that requires the caller and adds the tenant filter (`ordersFor(caller).byId(id)`)
- ORM global filters where the project's ORM has them (EF Core global query filters on `TenantId`; Prisma client extensions; SQLAlchemy `with_loader_criteria`), set from the request's tenant, with a test that a query without a tenant fails
- PostgreSQL row-level security as a second wall: set the tenant per transaction (`SET LOCAL app.tenant_id = …` or `set_config('app.tenant_id', …, true)`; a plain `SET` stays on a pooled connection and leaks into the next request) and write policies on each tenant table. The table owner and roles with `BYPASSRLS` skip policies: connect as a separate app role, or `ALTER TABLE … FORCE ROW LEVEL SECURITY`, and test that a query without the tenant set returns nothing

Raw SQL and admin scripts bypass helpers; review them by hand.

## Writes

- **No mass assignment:** parse writes with a schema that only contains the fields the caller may set. `tenant_id`, `owner_id`, `role`, `created_by`, prices and status fields that need a transition are set by the server.
- **Foreign keys in the body are resources too:** `POST /invoices` with `customerId` from another tenant must fail. Load every referenced resource scoped and check it.
- **Role changes** go through their own endpoint with their own permission, can't grant more than the granter has, and keep at least one owner per tenant.

## Background jobs, webhooks and events

A job that acts for a user carries the user and tenant IDs and calls the policy as that user; it doesn't run with superuser rights by default. System jobs that cross tenants are explicit, few, and logged.

## Caches

Cache keys include the tenant and, for per-user data, the user. A shared cache entry for "the dashboard" leaks one tenant's numbers to the next.

## Denials and audit

Log denied attempts (caller, action, resource ID) at a level someone watches; a burst of denials is often enumeration. Log grants of elevated access (support access, role changes) in the audit trail.
