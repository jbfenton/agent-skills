# Sessions and tokens

## Session cookies

```
Set-Cookie: __Host-session=<random id>; Path=/; Secure; HttpOnly; SameSite=Lax
```

- **`__Host-` prefix:** the browser only accepts it with `Secure`, `Path=/` and no `Domain`, so subdomains can't set or read it. Use it unless the session must be shared across subdomains.
- **`HttpOnly`:** scripts can't read it, so XSS can't steal it (it can still act as the user while the page is open).
- **`Secure`:** HTTPS only. Chrome and Firefox accept `Secure` cookies on `http://localhost`; Safari may not, so test local sign-in there over HTTPS or note the gap.
- **`SameSite`:** `Lax` for most apps (sent on top-level navigation, not on cross-site `POST`), `Strict` where links from other sites never need to land signed in.
- **The ID** is random (at least 128 bits from a secure generator). Store a hash of it server-side, so a leaked session table can't be replayed.
- **Rotate the ID** at sign-in and at every privilege change (MFA completed, role change), and destroy the old one. Without it, an attacker who planted an ID before login inherits the session.
- **Expiry:** an idle timeout and an absolute lifetime, both enforced on the server. Typical: 30 minutes to a few hours idle for sensitive apps, days for low-risk ones with "remember me"; absolute lifetime of days to weeks. Ask the user when it's a product decision.
- **Revocation:** sign-out deletes the server-side session. Password change, reset and MFA removal revoke every other session. Users can see and revoke their sessions.

## CSRF

Cookie sessions need CSRF protection on every state-changing request:

- `SameSite=Lax` or `Strict` blocks most cross-site `POST`s, but not all (same-site subdomains, older browsers, `GET`s that change state).
- Also check the `Origin` header (or `Sec-Fetch-Site`) on state-changing methods and reject cross-origin requests, or use the framework's CSRF tokens.
- Never change state on `GET`.

## Access and refresh tokens

For mobile apps, browser apps without a backend, and APIs:

- **Access tokens** short-lived (5–15 minutes), with the audience of the API they're for. The API validates signature, issuer, audience, expiry and any required scopes on every request; it never accepts tokens issued for other audiences, and pins the accepted algorithms (no `none`, no algorithm taken from the token header).
- **Refresh tokens** for public clients rotate on every use (the old one stops working, and reuse of an old one revokes the whole chain) or are sender-constrained (DPoP, mTLS), as RFC 9700 requires.
- **Storage:** platform keychain or keystore on mobile (`expo-secure-store`, Keychain, Android Keystore); in a browser, in memory, or better behind a backend-for-frontend so JavaScript never holds them. Never `localStorage`.
- **Revocation:** short access token lifetimes bound the damage; revoke refresh tokens on sign-out and password change.
- Keep claims small: identity, audience, scopes, tenant. Permissions that change often are looked up, not baked into tokens that live for minutes.

## API keys

For third-party developers and scripts: random, shown once, stored hashed with a visible prefix for identification (`sk_live_ab12…`), scoped to the least they need, with an owner, a creation date, a last-used date and an expiry; revocable by the user. Accept them only in a header, never in URLs (they end up in logs).

## Signing keys and secrets

Signing keys and client secrets live in the environment or a secrets manager, never in code. Prefer asymmetric signing (the provider's published keys) so APIs only need the public key. Plan rotation: publish the new key before signing with it, and keep the old one valid until its tokens expire.
