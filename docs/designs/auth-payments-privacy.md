# Design: auth, payments and privacy skills

Status: built in `skills/jbf-auth-identity/`, `skills/jbf-auth-access/`, `skills/jbf-pay-payments/` and `skills/jbf-privacy-data/` (2026-12-22). Checked against the official sources that day: OWASP cheat sheets and Top 10 2025, NIST SP 800-63B (800-63-4), RFC 9700, WebAuthn Level 3, Better Auth (which Auth.js has joined), ASP.NET Core Identity passkeys in .NET 10; Stripe API `2026-12-16.endive`, PayPal Orders v2 and webhooks, PCI DSS 4.0.1; GDPR, the UK Data (Use and Access) Act 2025, CCPA with the 2026 regulations. Not confirmed that day: the current SAQ A eligibility wording, the EU Digital Omnibus status and the ePrivacy text; the skills point to the official documents for those.

This covers the parts of a backend where a mistake is a security incident, a lost payment or a regulator's letter: who the caller is, what they may do, taking money, and handling personal data. It proposes **four skills**: `jbf-auth-identity`, `jbf-auth-access`, `jbf-pay-payments` and `jbf-privacy-data`. They build on `jbf-api-service`, which already says where auth plugs in, and on the project's stack (Node, FastAPI, ASP.NET Core).

These skills make code safer; they are not legal or compliance advice. Wherever a rule depends on law or a certification (GDPR, PCI DSS), the skill says what the code does and names the decision a person must make.

## The jobs

### `jbf-auth-identity`: login that doesn't leak accounts

When an agent adds or changes sign-in, it starts from the project's identity provider or auth library (hosted, or a maintained library), chooses sessions or tokens for the client types, and gets the details right: password hashing, passkeys and MFA, OAuth and OIDC flows, cookie flags, CSRF, reset and verification links, rate limits, and the audit events.

It prevents these failures:

- **Hand-rolled crypto and flows:** custom JWT signing, homemade refresh tokens, password hashing with a fast hash, OAuth without PKCE or `state`.
- **Tokens where they leak:** access tokens in `localStorage`, long-lived bearer tokens, sessions that never expire or survive a password change.
- **Account enumeration and takeover:** different responses for unknown users, reset links that don't expire or can be reused, email changes without re-verification, no rate limit on login.
- **Broken logout and revocation:** stateless tokens that can't be revoked, sessions left alive on other devices.
- **Missing audit trail:** no record of sign-ins, failures, MFA changes and password resets.

### `jbf-auth-access`: every request checked against what it touches

When an agent adds endpoints or features, it states the permission model (roles, permissions, ownership, tenants), enforces it on the server at the resource level in one place, and proves it with tests that try to reach other users' and other tenants' data.

It prevents these failures:

- **Broken object-level authorization:** `GET /orders/{id}` returns any order to any signed-in user.
- **Tenant leaks:** a query missing its tenant filter; a cache key without the tenant.
- **Checks only in the UI** or only at the route level.
- **Role sprawl:** `if (user.role === "admin" || user.role === "manager" || …)` scattered through the code.
- **Privilege escalation through mass assignment:** a user sending `role: "admin"` in a profile update.
- **Untested denials:** tests that only cover the allowed path.

### `jbf-pay-payments`: money taken once, recorded right, card data never touched

When an agent integrates payments or subscriptions, it uses the provider's hosted or embedded UI so card data never reaches the project's servers, creates payments server-side with idempotency keys, treats signed webhooks as the source of truth, keeps a local record that reconciles with the provider, and handles refunds, disputes, failed renewals and plan changes through the provider's billing features.

It prevents these failures:

- **Card data in scope:** card fields posted to the project's server, logged, or stored.
- **Trusting the client:** amounts or prices taken from the request; fulfilling an order on the browser's success redirect.
- **Double charges and missed events:** retries without idempotency keys; webhooks unsigned, unverified, not deduplicated, or processed out of order.
- **Entitlement drift:** a subscription cancelled at the provider but still active in the app, or the reverse.
- **Homemade billing:** proration, dunning, tax and invoices rebuilt by hand when the provider does them.
- **Live keys in development,** and test-mode flows never exercised end to end.

### `jbf-privacy-data`: personal data mapped, minimised and deletable

When an agent builds features that touch personal data, it records what's collected, why and where it flows; collects only what's needed; keeps it out of logs and analytics; sets retention; and makes access, export and deletion requests work across every store, including backups' and processors' follow-up.

It prevents these failures:

- **Unknown data:** no inventory of which tables, logs, caches, analytics tools and processors hold personal data.
- **Over-collection** and indefinite retention.
- **PII in logs,** error trackers, analytics events and URLs.
- **Deletion that misses copies:** a user deleted from the main table but still in search indexes, caches, the data warehouse and third-party tools.
- **Consent theatre:** pre-ticked boxes, tracking that loads before consent, consent not recorded.
- **No path for requests:** access and deletion handled by hand, late, or incompletely.

## Where they sit

| Concern | Owner |
|---|---|
| Where auth plugs into a service; `401` and `403` responses | `jbf-api-service`, `jbf-api-design` |
| **Sign-in, sessions, tokens, OAuth and OIDC, passkeys, MFA, reset flows** | **`jbf-auth-identity`** |
| **Roles, permissions, ownership, tenant isolation, authorization tests** | **`jbf-auth-access`** |
| **Checkout, payment intents, webhooks, refunds, subscriptions, entitlements, PCI scope** | **`jbf-pay-payments`** |
| **Data inventory, minimisation, retention, consent, access and deletion requests, PII in logs** | **`jbf-privacy-data`** |
| Columns and constraints for these tables | `jbf-db-schema` |
| Privacy notices and policies as documents | `jbf-docs-write` |
| Secrets storage and rotation in CI and hosting | Infrastructure: CI/CD group |
| Security review of a whole codebase | Cross-cutting: Security group |

## Proposed shape

```
skills/jbf-auth-identity/
├── SKILL.md
└── references/
    ├── choose.md      # provider or library first; sessions versus tokens by client type
    ├── flows.md       # password, passkeys, MFA, OAuth and OIDC with PKCE, magic links, reset and verification
    ├── sessions.md    # cookies, CSRF, expiry, rotation, revocation, access and refresh tokens for mobile and APIs
    ├── stacks.md      # the main options in Node, FastAPI and ASP.NET Core
    └── checks.md      # enumeration, rate limits, token handling, audit events, review list
skills/jbf-auth-access/
├── SKILL.md
└── references/
    ├── models.md      # roles, permissions, ownership, tenants, relationship-based; choosing the least that works
    ├── enforce.md     # one policy layer, resource-level checks, query scoping, mass assignment, stacks
    └── checks.md      # the allow/deny matrix tests, cross-user and cross-tenant probes, review list
skills/jbf-pay-payments/
├── SKILL.md
└── references/
    ├── flows.md       # hosted checkout, embedded elements, server-created payments, saved methods, SCA
    ├── webhooks.md    # signatures, idempotent handlers, ordering, retries, reconciliation
    ├── billing.md     # subscriptions, trials, plan changes, dunning, entitlements, tax and invoices through the provider
    ├── scope.md       # PCI scope: what keeps it at the lightest self-assessment, what never to store or log
    ├── providers.md   # Stripe in depth; PayPal's REST APIs and webhooks
    └── checks.md      # test-mode end to end, CLI webhook forwarding, failure cards, review list
skills/jbf-privacy-data/
├── SKILL.md
└── references/
    ├── inventory.md   # mapping personal data across stores, processors and logs; purposes and lawful basis to confirm
    ├── minimise.md    # collect less, pseudonymise, keep PII out of logs and analytics, retention and deletion jobs
    ├── requests.md    # access, export, correction, deletion across every store; verifying the requester
    ├── consent.md     # consent records, cookie and tracking consent, withdrawal
    └── checks.md      # PII scan of logs and events, deletion test across stores, review list
```

### Common steps

Each skill follows the house pattern: **find what's already true** (provider, libraries, existing model and data), classify the branch (build, change, review), design before code with the user shown the model (flows, permission matrix, payment states, data map), build on the project's tools, and **check** with tests that try the failure (another user's ID, a replayed webhook, a deleted user's data in the logs). Done means the reply shows the model and the evidence.

## Out of scope

- Building an identity provider or authorization server.
- Crypto primitives, key management services, HSMs.
- Fraud scoring, KYC and anti-money-laundering checks.
- Writing privacy policies, DPAs or records of processing as legal documents (`jbf-docs-write` can draft, a person approves).
- Certifying PCI DSS or GDPR compliance.

## Decisions

Taken on 2026-12-22.

1. **How to split.** Four skills: identity, access, payments (with billing through the provider), privacy.
2. **Names and areas.** Three areas: `jbf-auth-identity`, `jbf-auth-access`, `jbf-pay-payments`, `jbf-privacy-data`.
3. **Identity default.** The project's existing choice wins. For a new app, present a hosted provider and a self-hosted library with the trade-off, and let the user pick; never hand-roll.
4. **Payment providers.** Stripe in depth; PayPal's REST APIs and webhooks (not the legacy IPN); others as notes.
5. **Privacy law coverage.** GDPR and UK GDPR as the baseline, with notes where US state laws differ.
6. **Where the agent runs things.** Payment providers in test mode only, never live keys; auth with local test users; deletion tests on local or seeded data.
7. **Versions.** Detect the installed versions; facts checked against the official docs on 2026-12-22.
