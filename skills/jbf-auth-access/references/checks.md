# Checks

## Fixtures

Two tenants (A and B), and in tenant A at least: an owner or admin, a member, a viewer, and a second member. Each owns some resources. Tests sign in as each through the app's real auth path (or a test helper that issues a real session or token), not by mocking the policy.

## The matrix tests

Generate a test per matrix cell for each new or changed endpoint. Every deny gets a test; allows get at least one.

| Test | Expect |
|---|---|
| member A reads member A2's private resource by ID | `404` (or `403` where existence is visible) |
| user in tenant B reads tenant A's resource by ID | `404` |
| user in B updates or deletes A's resource | `404`, and the row is unchanged |
| viewer tries a member action; member tries an admin action | `403` |
| list endpoint as each role | only the rows that role may see; no row from B; correct totals |
| create with a foreign key from tenant B (`customerId`) | rejected |
| update that sends `role`, `tenant_id`, `owner_id` or a protected status | ignored or rejected; values unchanged |
| switch tenant to one the user isn't a member of (header or path) | `403` or `404` |
| signed out | `401` |
| background job run for a user | can't touch other tenants' data |

Assert the database state after denied writes, not only the status code.

## Coverage of routes

List every route the app exposes (the framework's route table, the generated OpenAPI spec, or a grep for route definitions) and confirm each one calls the policy or is explicitly marked public. Add a test that fails when a new route appears without a policy, where the framework makes that possible (a route registry check, a NestJS global guard that requires a decorator, ASP.NET Core's fallback policy requiring authentication).

## Probe by hand

Run the app locally, sign in as a user in tenant A in one browser and tenant B in another, and for each new endpoint copy a resource ID from A into B's requests (`curl -i` with B's cookie or token). Try IDs in paths, query strings, bodies and nested objects.

## Review list

- One policy layer; no role-name checks scattered in handlers; deny by default.
- Every handler loads the resource scoped to the caller's tenant and asks the policy before acting.
- Lists, counts, exports, search and aggregates filter in the query by tenant and visibility.
- Writes parse an allow-list of fields; server-set fields can't be sent; referenced resources are loaded scoped.
- The current tenant comes from a verified membership, never from an unchecked client value.
- Denials use `404` where existence would leak.
- Jobs, webhooks and resolvers call the same policy.
- Cache keys include tenant and user where data differs.
- Elevated access is time-limited and audited; denials are logged.
- Every route is covered by the policy or marked public, with a test that catches new ones.
