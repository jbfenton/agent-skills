# Choosing a provider or library

## Hosted provider or self-hosted library

| | Hosted provider (Clerk, Auth0, WorkOS, Microsoft Entra ID, Amazon Cognito, Supabase Auth, Firebase Auth) | Self-hosted library (Better Auth, ASP.NET Core Identity, a FastAPI or Django library) |
|---|---|---|
| Effort | lowest: hosted screens, MFA, passkeys, social login configured in a dashboard | more: the app renders screens and runs the flows through the library |
| Enterprise SSO (SAML, OIDC per customer, SCIM) | usually built in (WorkOS, Auth0, Entra ID focus on it) | possible with plugins or extra services; more work |
| Cost | per monthly active user; grows with the user base | hosting only |
| Data | user records live with the provider, in its regions | in the app's own database |
| Lock-in | migrating out means exporting users and password hashes (check the provider allows it) | none beyond the library |
| Outage | the provider's outage is the app's sign-in outage | the app's own |

Questions that usually decide it: Do customers need SSO with their own identity provider? Must user data stay in a region or the app's database? How many users, and at what price per user? Does the team want to own sign-in screens?

Present one option of each kind that fits the stack, with this trade-off, and let the user choose.

## By stack

- **Next.js / Node:** Better Auth (Auth.js is now part of the Better Auth project; existing Auth.js apps keep working, but check its docs for the migration path before starting new work on it). Hosted: Clerk, Auth0, WorkOS.
- **FastAPI:** usually a hosted provider or an OIDC provider (Keycloak, Authentik, Zitadel when self-hosting is required) with the API validating tokens; FastAPI Users is in maintenance mode (fixes only), so check its status before choosing it for new work. The FastAPI tutorial's JWT example (PyJWT, `pwdlib` with Argon2) shows the mechanics; it isn't a full account system.
- **ASP.NET Core:** ASP.NET Core Identity for accounts in the app's database (passkeys built in since .NET 10); Microsoft Entra ID (or Entra External ID for customer accounts) through `Microsoft.Identity.Web` when the organisation uses Microsoft.
- **Mobile apps:** whatever the backend uses, through the system browser with PKCE (`expo-auth-session`, AppAuth), never an embedded web view for third-party login.

## Sessions or tokens

Decide per client type:

| Client | Use |
|---|---|
| Server-rendered web app, or a Next.js app with its own backend | a server-side session in an `HttpOnly` cookie |
| Single-page app with an API on the same site | a session cookie; the API reads it |
| Single-page app calling APIs on other domains | a backend-for-frontend: a small server holds the tokens and gives the browser a session cookie (the current IETF guidance for browser apps). Tokens in JavaScript are the fallback, with short lifetimes |
| Mobile app | access and refresh tokens from an OAuth flow with PKCE, stored in the platform keychain or keystore |
| Service to service | client credentials, or the platform's workload identity |
| Third-party developers | API keys or OAuth client credentials, scoped and revocable |

A stateless JWT as the browser's session is the common mistake: it can't be revoked before expiry, it grows with claims, and kept in `localStorage` any XSS can steal it. Use JWTs as short-lived access tokens between services and APIs, not as login sessions.
