# Checks

Use seeded test users with recognisable values (`privacy-test+1@example.com`, a unique name like `Zelda Testperson`), so their data can be searched for everywhere.

## PII scan

Run the affected flows locally with a test user, then search for the test values in:

- application logs and the local error tracker output
- analytics and event payloads (the browser's network panel, or the SDK's debug mode)
- URLs in server access logs
- any queue messages or outbound webhook payloads

Each hit outside the map's stores is a finding: redact, remove, or add it to the map with a purpose and retention.

## Requests

For a seeded user with data in every store the map lists:

- **Export:** run it; the file contains the person's data from every store, in JSON or CSV, without other people's data or secrets.
- **Delete:** run it; then search every store (tables by user ID and email, search index, cache, uploads, local copies of processor data, logs where deletable) for the test values. Only the records kept under a stated exception remain, minimal and labelled. Processor deletions are called (in tests, against fakes or the processor's sandbox; never against a real account without asking).
- Run deletion twice: the second run succeeds and changes nothing.
- After deletion, the user's sessions and tokens are rejected.

## Consent

In a fresh browser profile, load the site and, before choosing anything, check the network panel and cookies: no analytics, advertising or replay requests, no non-essential cookies. Reject all: still none, and the site works. Accept one category: only its tools load. Send `Sec-GPC: 1` (or enable GPC): advertising and sharing stay off.

## Retention

Run the retention job against seeded rows past their period: they're deleted or anonymised; rows inside the period stay.

## Review list

- Every new field has a purpose, basis (user-decided), stores, recipients and retention in the data map, updated in this change.
- No personal data in logs, URLs, analytics events or error reports beyond what the map allows; logger and error tracker redaction configured.
- Identifying fields concentrated in few tables; others reference IDs.
- Special-category, children's and criminal data flagged to the user.
- Tracking loads only after consent for its category; reject is as easy as accept; consent recorded with version; withdrawal works; GPC honoured.
- Requests are verified; export covers every store in a machine-readable format; deletion walks every store and processor, is idempotent, and keeps only documented exceptions.
- Retention jobs exist for every row with a period; soft deletes have a hard-delete date; backups' retention is stated.
- Processors and transfers are listed for the user to confirm agreements.
