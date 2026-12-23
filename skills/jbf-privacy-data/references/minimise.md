# Minimising

Data protection by design and by default (GDPR Art. 25): the default setting collects and exposes the least.

## Collect less

- For every new field, name the purpose that needs it. No purpose, no field. "Might be useful later" isn't a purpose.
- Prefer coarse over precise: birth year or an over-18 flag instead of a birth date; city instead of coordinates; a truncated IP for analytics.
- Optional fields are optional in the UI and the schema, with a stated reason when asked.

## Keep it out of logs, URLs and events

- **Logs:** log IDs, not names, emails, addresses or request bodies. Configure redaction in the logger (pino `redact`, structlog processors, Serilog destructuring policies) for known fields, and never log whole objects that contain personal data.
- **Error tracking:** turn off sending request bodies, cookies and local variables by default; scrub known fields in the SDK's before-send hook.
- **URLs:** no emails, names or tokens in paths or query strings; they end up in logs, browser history and referrer headers. Use opaque IDs, and `POST` for searches by personal data.
- **Analytics events:** a pseudonymous user ID and the event, never email or free text the user typed. Session replay masks all inputs and text by default.
- **Emails and notifications:** send the minimum; link to the app for details.

## Pseudonymise and separate

- Reference people by internal IDs in most tables, keeping identifying fields in one place (`users`, `profiles`). Deleting or anonymising that one place then covers most of the system.
- Hash or tokenise identifiers sent to analytics and processors where they only need to tell people apart (a keyed hash, so it can't be reversed by guessing).
- Pseudonymised data is still personal data under GDPR; it lowers risk but doesn't take data out of scope. Anonymised data (no reasonable way back to a person) is out of scope, and genuine anonymisation is hard: aggregates over small groups and rich event histories re-identify.
- Encrypt especially sensitive fields at the application level where the threat model needs it (database dumps, broad read access), with keys outside the database.

## Retention

- Every map row has a retention period, decided by the user (legal minimums such as tax records, and product needs).
- A scheduled job deletes or anonymises data past retention: expired sessions, old logs (set the log host's retention too), unverified accounts, closed accounts after their grace period, old exports.
- Soft-deleted rows count as stored; give them a hard-delete date.
- Backups age out on their own schedule; the map states it. Restoring a backup re-applies deletions made since (keep a list of deleted user IDs, which is itself minimal data).
