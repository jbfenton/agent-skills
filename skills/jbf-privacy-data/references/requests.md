# Data subject requests

People can ask to access, export, correct and delete their data, and to object or restrict processing (GDPR Arts 15–22). Under GDPR the answer is due within one month, extendable by two further months for complex cases, with the extension explained within the first month (Art. 12(3)). In the UK, access searches need to be reasonable and proportionate. US state laws have their own timelines (see `inventory.md`).

## Verify the requester

Requests from a signed-in user are verified by their session (plus a fresh sign-in or MFA for deletion and export). Requests by email or form for someone not signed in need verification proportionate to the data: a confirmation link to the account's email, never just "the email address matches". Never send an export to an address other than the account's.

## Access and export

- Collect the person's data from every store in the map, keyed by their user ID and identifiers (email, customer IDs at processors).
- Portability (Art. 20) covers data they provided and data observed about them, under consent or contract, in a structured, commonly used, machine-readable format: JSON or CSV, one file per kind, in a zip.
- Include what's needed to understand it (field meanings), and exclude other people's personal data (another user's name in a shared thread may need redacting) and secrets (password hashes, tokens).
- Generate exports in a job, store them briefly with a signed, expiring link, and delete them after download or a few days.

## Correction

Users edit most fields themselves; corrections to fields they can't edit go through support, and propagate to processors that hold copies.

## Deletion

- One deletion routine per person that walks every store in the map: delete or anonymise rows, remove from search indexes and caches, delete uploads, call each processor's deletion API (email tool, CRM, analytics, support desk, the auth provider), and record what was done.
- **Keep what must be kept**, under its own basis: invoices and tax records, records needed for legal claims, fraud prevention (Art. 17(3) lists the exceptions). Keep them minimal and separated, and tell the person what was kept and why.
- **Anonymise rather than delete** where removing rows breaks other people's records (a comment in a shared project becomes "Deleted user").
- Run it as a job with retries and a status, idempotent so it can run twice safely, and finish within the deadline.
- Backups: deletions aren't applied inside backups; they age out, and restores re-run deletions (see `minimise.md`). State this in the response.
- After deletion, sign the person out everywhere and revoke their tokens and API keys.

## Objection, restriction and consent withdrawal

- Objection to direct marketing is absolute: unsubscribe everywhere, keep a suppression entry (a hash of the email) so they aren't re-added.
- Restriction means the data is kept but not used: a flag the relevant jobs and features check.
- Withdrawn consent stops the processing that relied on it, from then on.

## Record

Log each request: type, received date, verification, stores reached, completion date, and anything kept with the reason. Keep the log minimal (no copies of the exported data).
