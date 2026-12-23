---
name: jbf-auth-access
description: Designs and enforces authorization (roles, permissions, resource ownership, tenant isolation, sharing) as one policy layer checked on the server against the resource each request touches, with queries scoped by tenant and a test matrix that tries other users' and other tenants' data. Use when adding protected endpoints or features, adding roles, teams, organisations or multi-tenancy, sharing or inviting, fixing a data leak between users or tenants, or reviewing permission checks.
---

# Access

Authorization answers, for every request: may **this caller** do **this action** to **this resource**. The failure that tops the OWASP lists is the missing check: a signed-in user reads another user's order by changing an ID. So the check happens on the server, against the actual resource, in one **policy** layer that every path goes through; and every query that loads tenant data is **scoped** to the caller's tenant before it runs.

**The project wins.** Use its existing roles, permission library and patterns. Facts about a library come from its docs; detect the installed versions.

Who the caller is comes from `jbf-auth-identity`; this skill starts from an authenticated caller.

## 1. Find what's already true

Read the user, role, membership and tenant tables, the auth middleware, and several handlers that load and change data, and list:

- how the caller arrives in a handler (user ID, tenant or organisation ID, roles, scopes)
- the existing model: roles, permissions, ownership columns (`owner_id`, `created_by`), tenant columns, sharing tables
- where checks happen today: middleware, decorators, guards, inline `if`s, the UI only, nowhere
- how queries are scoped: a tenant filter in each query, a repository that adds it, row-level security, or not at all
- the permission library, if any (CASL, Casbin, Oso, OpenFGA, SpiceDB, ASP.NET Core policies, the framework's guards)

Then classify the request:

- **Design:** a new model (adding teams, organisations, sharing) or a new feature's permissions. Steps 2–5.
- **Enforce:** new endpoints or features on the existing model. Steps 3–5.
- **Review:** run the review list in `references/checks.md` against the code and report each finding as `<file>:<line> problem → fix`.

This step is done when the caller's identity in a handler, the model and the current enforcement points are listed.

## 2. Model

Follow `references/models.md`: pick the simplest model that answers the product's questions (ownership, then roles within a tenant, then relationships for sharing). Write a **permission matrix** of roles (or relationships) against actions on each resource type, and show it to the user before building.

| Action | Owner | Member | Admin | Other tenant |
|---|---|---|---|---|

## 3. Enforce

Following `references/enforce.md`:

- one policy function or module that answers `can(caller, action, resource)`, used by every handler and job
- every handler loads the resource scoped to the caller's tenant, then asks the policy before acting
- list endpoints filter in the query, never after loading
- writes accept only the fields the caller may set (no mass assignment of `role`, `tenant_id`, `owner_id`)
- denials return `404` when the resource's existence would leak, else `403`

## 4. Test the matrix

Write a test for every cell of the matrix that matters, especially every **deny**, following `references/checks.md`: another user's resource by ID, another tenant's, a lower role trying an admin action, a list that must not include others' rows, a write that tries to set a protected field. Tests use real fixtures for two tenants and several roles.

## 5. Probe

Run the app locally, sign in as test users from two tenants, and try the cross-user and cross-tenant requests by hand for the new endpoints. Fix what fails and test again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, the model, and the permission matrix
- where the policy lives and each endpoint that calls it
- how queries are scoped to the tenant
- the deny tests and probes, with their results
- any endpoint or job found without a check, and what was done about it

An endpoint whose deny cases weren't tested isn't finished.
