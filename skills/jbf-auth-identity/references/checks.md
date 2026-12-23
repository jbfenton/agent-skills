# Checks

Run against the local app with test users and the provider's development tenant or test mode. Automate what the test suite can hold; probe the rest by hand with `curl -i` or the browser, and report each probe.

## Probes

| Probe | Pass when |
|---|---|
| **Enumeration:** sign in with an unknown email and with a known email and wrong password; start a reset and a sign-up for both | same status, same body, similar timing for both |
| **Brute force:** 20 wrong passwords for one account | delays or a temporary block begin; the real user can still recover |
| **Reset link:** use it twice; use it after an hour; request two and use the first | only the first use of the newest link works; every other session is signed out afterwards |
| **Session fixation:** note the session cookie before sign-in, sign in | the cookie value changed |
| **Expiry:** wait past the idle timeout (or shorten it in test config) | the session is rejected server-side |
| **Logout:** sign out, replay the old cookie or refresh token | rejected |
| **Password change:** change it in one session | other sessions and refresh tokens are revoked |
| **CSRF:** send a state-changing request with the session cookie and a foreign `Origin` | rejected |
| **Cookie flags:** inspect `Set-Cookie` | `Secure`, `HttpOnly`, `SameSite`, `__Host-` (or a stated reason) |
| **Tokens:** send an expired token, one for another audience, one with `alg: none`, one signed with a different key | all `401` |
| **Token storage:** search the client code for `localStorage`/`sessionStorage` writes of tokens | none |
| **OAuth callback:** replay a callback with a changed `state`; try `returnTo=https://evil.example` | rejected; redirect stays on allowed origins |
| **Account linking:** social login with an unverified email matching an existing account | not linked automatically |
| **Audit:** do each event once | each appears in the audit log with no secret in it |

## Review list

- No hand-rolled hashing, signing, OAuth or session storage; the provider or library is configured, not reimplemented.
- Password hashing is Argon2id, scrypt or bcrypt with current parameters; rules follow NIST (length, breach check, no composition or rotation).
- Every flow returns the same response for existing and unknown accounts.
- Sessions: random IDs stored hashed, rotated at sign-in and privilege change, idle and absolute expiry, revocation on sign-out and password change.
- Cookies: `Secure`, `HttpOnly`, `SameSite`, `__Host-` where possible; CSRF defended on every state-changing request; no state change on `GET`.
- OAuth: code flow with PKCE, `state` and `nonce`, ID tokens fully validated, exact redirect URIs, no open redirects, users keyed by `iss` + `sub`.
- Tokens: short-lived access tokens with audience checks and pinned algorithms; refresh tokens rotated or sender-constrained; nothing in `localStorage`.
- Reset, verification and magic-link tokens: random, hashed, single use, short-lived.
- Step-up authentication before email, password, MFA and key changes.
- Rate limits on every auth endpoint; no permanent lockout.
- Audit events for every security-relevant action, with no secrets; users notified of changes.
- Secrets and signing keys in the environment, with a rotation plan.
