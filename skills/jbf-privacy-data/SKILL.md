---
name: jbf-privacy-data
description: Handles personal data in code the way GDPR, UK GDPR and US state privacy laws expect, by mapping what's collected, why and where it flows (tables, logs, caches, analytics, processors), collecting less, keeping it out of logs and events, setting retention, gating tracking on consent, and making access, export and deletion requests work across every store, with tests that prove a deleted user is gone. Use when building features that collect or share personal data, adding analytics, cookies or third-party tools, handling data subject or deletion requests, setting retention, or reviewing code for PII leaks.
---

# Privacy

Personal data is anything that identifies a person directly or through combination: names, emails, IDs, IP addresses, device IDs, location, and anything linked to them. Pseudonymised data (a user ID instead of a name) is still personal data. The work is a **data map** kept true as code changes: for every piece of personal data, where it's stored, why, on what basis, who it's shared with, and when it's deleted. Everything else (minimising, consent, requests, retention) follows from the map.

**This is engineering, not legal advice.** The lawful basis for each purpose, retention periods, consent wording and notices are decisions for the user and their legal or privacy contact. The skill records those decisions and makes the code obey them; it names every decision it needs rather than making it.

**The project wins.** Use its existing data map, consent tool, request process and deletion jobs. Laws change: facts come from the official texts and regulators' guidance; flag anything that depends on a jurisdiction the user hasn't named.

## 1. Find what's already true

Read the schema, models, logging setup, analytics and tracking code, third-party SDKs and integrations, background jobs, and any privacy docs, and list:

- the personal data the change touches, field by field, and every place it's stored or sent: tables, search indexes, caches, files and uploads, logs, error tracking, analytics, email and CRM tools, data warehouse, backups
- the processors (third parties that receive it) and where they are
- any existing data map, records of processing, consent tool, retention jobs, and request handling
- the jurisdictions in play: where users are, where the business is established

Then classify the request:

- **Feature:** new or changed collection or sharing. Steps 2–5.
- **Requests:** build or fix access, export, correction and deletion. Steps 2–5 with `references/requests.md`.
- **Tracking:** analytics, cookies, pixels, session replay. Steps 2–5 with `references/consent.md`.
- **Review:** run the review list in `references/checks.md` and report each finding as `<file>:<line> problem → fix`.

This step is done when every store and recipient of the affected data is listed.

## 2. Map

Following `references/inventory.md`, write the map rows for the affected data: field, purpose, lawful basis (as decided by the user), stores, recipients, retention, and how a request reaches each store. Mark each open decision, and ask the user for them before building.

## 3. Minimise

Following `references/minimise.md`: collect only fields the purpose needs, keep personal data out of logs, URLs, analytics events and error reports, pseudonymise where the purpose allows, and set retention with a deletion job.

## 4. Build

Build the feature with the map's rules: consent gates before tracking loads (`references/consent.md`), request handling that reaches every store (`references/requests.md`), and retention jobs. Update the data map in the repo.

## 5. Check

Follow `references/checks.md`: scan logs and events from a test run for personal data, run access, export and deletion for a seeded test user and confirm the result in every store, confirm tracking doesn't load before consent. Use seeded test data only.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, the jurisdictions, and the map rows for the affected data
- the decisions taken by the user, and those still open
- what was minimised, and the retention set
- the check results: PII scan, request run per store, consent gating
- stores the code can't reach (backups, processors), with how they're handled

A deletion path not proven against every store isn't finished.
