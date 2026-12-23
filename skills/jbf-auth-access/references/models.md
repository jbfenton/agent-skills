# Permission models

Use the simplest model that answers the product's questions, and grow it only when a real requirement needs the next one.

## Ownership

A resource belongs to a user (`owner_id`). The rule: only the owner may read or change it. Enough for personal apps (notes, settings, a user's own orders). Most apps start here and still need it later: "members can edit their own comments".

## Tenants

A **tenant** (organisation, workspace, account, team) owns data, and users are members of one or more tenants. Every tenant-owned table has a `tenant_id`, and nothing crosses tenants unless a feature says so explicitly. Decide early:

- Can a user belong to several tenants? Then the current tenant is chosen per request (a path segment, a header, or a session value) and checked against memberships on every request; it never comes from an unchecked client value.
- Are IDs globally unique? They should be, so a leaked ID from one tenant can't collide with another's rows.
- Is isolation in the database too? Row-level security (PostgreSQL `CREATE POLICY` with the tenant from a session setting) adds a second wall under the app's checks, at the cost of setting the tenant in every transaction (see `enforce.md` for the pooling and table-owner traps). Separate schemas or databases per tenant are for strict contractual isolation.

## Roles

Roles group permissions within a tenant: `owner`, `admin`, `member`, `viewer`. Keep roles few and map them to **permissions** (`invoice:read`, `invoice:approve`, `member:invite`) in one table or file; code checks permissions, never role names. Then adding a role, or changing what `member` can do, is a one-place edit instead of a search through every `if`.

- A role is per membership (Dana is admin in Acme, viewer in Globex), not per user.
- System-wide roles (support staff, platform admin) are separate from tenant roles, audited, and ideally time-limited ("support access for 1 hour, granted by the customer").
- Custom roles per tenant are a product feature; build them only when customers ask, as data (role → permissions) rather than code.

## Attributes and conditions

Some rules depend on the resource's state or the caller's attributes: "approvers can approve invoices under €10,000 that they didn't create", "drafts are visible only to their author". These are conditions in the policy, next to the permission check, not separate role types. Keep them in the policy module so they're tested in one place.

## Relationships and sharing

When access flows through relationships (a document shared with a user or a group; folders inheriting from parents; a project's members), model the relationships as data: `(resource, relation, subject)` rows such as `(doc:42, editor, user:7)` or `(doc:42, viewer, group:design)`. The policy asks whether a path of relationships connects the caller to the resource.

- In the app's database, for one or two levels (direct shares and groups).
- A relationship-based authorization service (OpenFGA, SpiceDB, or a hosted equivalent) when inheritance gets deep, lists must be filtered by permission at scale, or several services must agree. It adds a system to run and keep in sync; choose it deliberately.

## The permission matrix

Write it for every resource type the change touches: rows are actions, columns are roles or relationships, plus a column for "another tenant" (always deny) and "anonymous" (usually deny). Mark conditions in the cells ("own only", "under €10,000"). The matrix is what tests are generated from, and what the user signs off on.
