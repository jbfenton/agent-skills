# Stacks

Pointers to the maintained option per stack and what the project still has to do. Check the installed version's docs for setup; these move quickly.

## Next.js and Node

- **Better Auth:** configured in one server file with a database adapter; plugins add passkeys, two-factor, organisations and SSO. Mount its handler on the route it documents, read the session on the server (in Server Components, route handlers and server actions), and never trust a session read only in client code.
- **Auth.js** (existing apps): now maintained as part of the Better Auth project. Keep it working, check its docs before adding features, and raise migration as a separate decision.
- **Hosted providers** (Clerk, Auth0, WorkOS): their Next.js SDKs provide middleware or proxy helpers and server functions to read the user. Still check authorization in each handler (`jbf-auth-access`).
- **Express, Fastify, Hono APIs** behind a provider: validate bearer tokens with a JOSE library (`jose`) against the provider's JWKS URL, checking issuer and audience; or use the provider's SDK middleware.
- **Passkeys without a full library:** `@simplewebauthn/server` and `@simplewebauthn/browser` handle the WebAuthn ceremonies; the app stores credentials and challenges.

## FastAPI

- A dependency (`CurrentUser = Annotated[User, Depends(current_user)]`) validates the session cookie or bearer token and loads the user; every protected route takes it.
- Tokens from a provider: validate with PyJWT (`jwt.decode` with `algorithms=[...]`, `audience=`, `issuer=`, the key from the provider's JWKS via `PyJWKClient`).
- Passwords in the app: `pwdlib` with Argon2 (`PasswordHash.recommended()`), as the FastAPI docs now use; `passlib` is unmaintained.
- `OAuth2PasswordBearer` in the docs is the token-extraction helper for the tutorial's password flow; browser apps are better served by a cookie session or a provider.

## ASP.NET Core

- **ASP.NET Core Identity** for accounts in the app's database: password hashing, lockout, two-factor, and passkeys (.NET 10+, via `SignInManager` passkey methods; only the Blazor template ships passkey UI, so other front ends build their own). Cookie authentication for web apps.
- **Microsoft Entra ID / External ID:** `Microsoft.Identity.Web` (`AddMicrosoftIdentityWebApp` for sign-in, `AddMicrosoftIdentityWebApi` for APIs).
- **APIs with any OIDC provider:** `AddAuthentication().AddJwtBearer(o => { o.Authority = …; o.Audience = …; })`, which validates issuer, audience, lifetime and signature from the provider's metadata.
- Antiforgery is built into Razor Pages, MVC forms and Blazor; minimal API form endpoints need `UseAntiforgery()` and the antiforgery token.

## Mobile (React Native, Expo)

OAuth through the system browser with PKCE (`expo-auth-session`, or the provider's SDK), tokens in `expo-secure-store`, refresh with rotation, and deep-link redirect URIs registered exactly. Deep-link handling after sign-in is `jbf-mobile-app`.
