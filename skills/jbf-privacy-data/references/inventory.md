# The data map

Keep it in the repo (for example `docs/privacy/data-map.md`, or the project's existing place), one row per field or group of fields, updated in the same change as the code. It feeds the organisation's records of processing (GDPR Art. 30), which the user or their privacy contact owns.

| Data | Purpose | Lawful basis | Stored in | Sent to | Retention | Request handling |
|---|---|---|---|---|---|---|
| email | account sign-in, receipts | contract | `users`, auth provider | email provider | account life + 30 days | export, delete, correct |
| IP address | security logs | legitimate interests | logs | log host | 30 days | expires; included in access requests where findable by user |

## Finding every store

- Search the schema and models for the fields, and their foreign keys (a user ID in another table links that row to the person).
- Follow each write path: background jobs, event publishers, webhooks out, file uploads, emails sent.
- Check logs and error tracking: request logs with bodies, query strings, user agents, IPs.
- Check the client: analytics SDKs, tag managers, session replay, feature-flag tools, A/B testing, chat widgets, fonts and CDNs that receive IPs.
- Check derived copies: search indexes, caches, the warehouse, exports, ML training sets, backups.
- Every third party that receives personal data is a **processor** (needs a data processing agreement, GDPR Art. 28) or an independent controller; transfers outside the EEA or UK need a transfer mechanism. These are the user's to confirm; the map lists them.

## Lawful basis and special data

Each purpose needs one basis (GDPR Art. 6): consent, contract, legal obligation, vital interests, public task, or legitimate interests. The user decides it; the code must then match it (consent-based processing stops when consent is withdrawn; contract-based data is limited to what the contract needs).

Special categories (health, biometrics, religion, ethnicity, sexual orientation, political opinions, union membership; GDPR Art. 9), criminal data (Art. 10) and children's data (consent age 16 by default, member states may lower it to 13; 13 in the UK; Art. 8) need extra conditions. Flag them to the user whenever they appear.

## US state laws, briefly

California (CCPA as amended by CPRA) and other states give rights to know, delete, correct and opt out of "sale" or "sharing" for advertising. Differences that change the code: requests are answered within 45 days (extendable by 45), opt-outs as soon as feasible and within 15 business days; a "Do Not Sell or Share My Personal Information" link where data is sold or shared; the Global Privacy Control browser signal must be honoured as an opt-out. California's 2026 regulations add risk assessments and automated decision-making rules; flag them where the feature profiles people or makes significant automated decisions.
