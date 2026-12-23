# Flows

Checked on 2026-12-22 against NIST SP 800-63B (the 800-63-4 revision), the OWASP cheat sheets, RFC 9700 (OAuth security best practice) and WebAuthn Level 3.

## Passwords

- **Hashing:** the library's default if it is one of these; otherwise Argon2id (OWASP minimum: 19 MiB memory, 2 iterations, parallelism 1), or scrypt, or bcrypt (cost 10 or more; it ignores bytes past 72, so cap input length) for existing systems. PBKDF2 only where FIPS requires it. Never a fast hash (SHA-256, MD5), with or without a salt.
- **Upgrade on login:** when a stored hash uses old parameters, rehash the password after a successful login.
- **Rules (NIST):** at least 15 characters when the password is the only factor, at least 8 when it's always used with MFA; allow at least 64; no composition rules (must contain a digit and a symbol); no forced periodic changes, but force a change on evidence of compromise; check new passwords against a breached-password list (the k-anonymity range API of a breach corpus, or a downloaded list) and common words.
- Allow paste and password managers. Show a strength hint, not rules.

## Passkeys

WebAuthn passkeys are phishing-resistant and replace both password and second factor. Offer them where the library supports it (Better Auth's passkey plugin, ASP.NET Core Identity in .NET 10+, SimpleWebAuthn underneath many Node setups, hosted providers).

- The relying party ID is the site's registrable domain; changing it orphans every passkey, so choose it once.
- Let users register several passkeys and name them, and keep a recovery path (another passkey, a recovery code, or verified email plus a delay).
- Don't assume a passkey is hardware-bound; synced passkeys live in password managers.

## MFA

- Order of preference: passkeys, authenticator app (TOTP), then SMS or email codes only as a fallback (SIM swaps and inbox takeovers defeat them).
- Recovery codes at enrolment: shown once, stored hashed, each usable once.
- Ask again for MFA (step-up) before sensitive actions: changing email, password or MFA, adding API keys, large payments.
- Rate limit code attempts per account.

## OAuth and OIDC (social and enterprise login)

- **Authorization code flow with PKCE** for every client; RFC 9700 makes PKCE mandatory for public clients (SPAs, mobile) and recommends it for confidential ones. The implicit flow and the password grant are out.
- **`state`** (or PKCE plus the library's CSRF protection) ties the callback to the browser that started it; **`nonce`** binds the ID token to the request.
- **Validate the ID token**: signature against the provider's published keys, `iss`, `aud` equal to your client ID, `exp`, `nonce`. Libraries do this; confirm they're configured to.
- **Exact redirect URIs** registered with the provider; no wildcards, no open redirects in the app's own `returnTo` parameter (allow only relative paths or a list of origins).
- **Linking accounts by email:** only link a social login to an existing account when the provider says the email is verified, and preferably after the user signs in to the existing account. Otherwise an attacker who registers a victim's email at a lax provider takes over the account.
- Identify users by the provider's stable subject (`iss` + `sub`), not by email, which can change.

## Magic links and email codes

- Single use, short-lived (10–15 minutes), bound to the browser that requested them where possible (a code typed into the same tab, or a cookie set at request time).
- Email link scanners pre-fetch links: make the link open a page with a button that completes sign-in, rather than signing in on `GET`.

## Sign-up, verification and reset

- **Same response for existing and new accounts.** Sign-up with a taken email says "check your email" and sends the existing user a "someone tried to register" message; password reset always says "if an account exists, we've sent a link".
- **Reset tokens:** random (at least 128 bits), stored hashed, single use, expire in under an hour, invalidated when the password changes or a newer token is issued. The reset kills all other sessions.
- **Email change:** confirm with the current password or a fresh MFA, send a confirmation to the new address and a notice to the old one, and only switch after the new one is confirmed.
- **Verification:** unverified accounts can't receive anything sensitive or be linked to social logins.

## Rate limits and lockout

Limit login, MFA, reset and sign-up attempts per account and per IP, with growing delays rather than permanent lockout (which lets anyone lock a victim out). Add a CAPTCHA or proof-of-work only after repeated failures. Respond in roughly the same time whether the user exists or not (hash a dummy password for unknown users).

## Audit events

Record, with time, user ID, IP and user agent: sign-in success and failure, MFA success and failure, MFA enrolled or removed, passkey added or removed, password changed or reset, email changed, session revoked, API key created or revoked, account locked. Never record passwords, codes, tokens or full reset links. Notify the user on security-relevant changes.
