---
name: jbf-auth-identity
description: Adds and changes sign-in (passwords, passkeys, MFA, OAuth and OIDC social or enterprise login, magic links, reset and verification) on the project's identity provider or auth library, with sessions or tokens chosen per client type, cookies and CSRF set right, and tests that try enumeration, reuse and revocation. Use when adding login, sign-up or SSO, choosing an auth provider or library, handling sessions, JWTs or refresh tokens, fixing logout, password reset or account takeover risks, or reviewing auth code.
---

# Identity

Identity answers one question per request: **who is calling**, and how sure are we. The rule that prevents most incidents is **don't build the primitives**: password hashing, token signing, OAuth flows and session stores come from a maintained provider or library, configured carefully. The project's code owns the parts only it can own: which flows to offer, what happens at sign-up, what each event is logged as, and the tests.

**The project wins.** If it already has an identity provider or auth library, extend that one. Facts about a provider or library come from its docs; detect the installed versions.

What callers may do once identified is `jbf-auth-access`.

## 1. Find what's already true

Read the auth setup (provider config, auth library, middleware, user and session tables, login routes and screens) and list:

- the provider or library and version, or "none yet"
- the client types: server-rendered web, a single-page app, a mobile app, other services, third-party API clients
- the flows in use: password, passkeys, MFA, social or enterprise login, magic links, API keys
- how a signed-in request is recognised: a session cookie, a bearer token, both
- where users, sessions and credentials are stored, and what the user table holds
- the audit events recorded today, and rate limits on auth endpoints

Then classify the request:

- **Choose:** the app has no auth yet. Steps 2–5.
- **Add:** a new flow or client type on the existing setup. Steps 3–5.
- **Change:** alter an existing flow (expiry, MFA policy, provider migration). Steps 3–5.
- **Review:** run the review list in `references/checks.md` against the auth code and report each finding as `<file>:<line> problem → fix`.

This step is done when the provider, the client types and the recognition method are listed.

## 2. Choose (new apps only)

Follow `references/choose.md`. Present the user with a hosted provider and a self-hosted library that fit the stack, with the trade-off (cost, data location, lock-in, effort, enterprise SSO needs), and let them pick. Never offer to hand-roll.

## 3. Design the flows

For each flow, following `references/flows.md` and `references/sessions.md`, write down: the steps the user sees, what the server checks at each, what's stored, how long each credential lives, how it's revoked, and the audit events. Show the user before building when the flow is new.

## 4. Build

Configure the provider or library for the flows, using the stack notes in `references/stacks.md`. Keep secrets (client secrets, signing keys) in the environment. Write the project-owned parts: the sign-up hook that creates the app's user record, the mapping from the identity to the app's user, the audit events, and the rate limits.

## 5. Check

Run the tests and probes in `references/checks.md` against the local app with test users: enumeration, brute force limits, reset and verification links, session fixation and expiry, logout and revocation, CSRF, and token storage. Use test users and the provider's development tenant only.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, the provider or library and version, and the client types
- each flow with its steps, credential lifetimes and revocation
- the probes run and their results
- the audit events recorded
- decisions left to the user (MFA policy, session length, enterprise SSO), if any

A flow that wasn't probed for enumeration and revocation isn't finished.
