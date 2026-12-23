---
name: jbf-pay-payments
description: Integrates payments and subscriptions with Stripe or PayPal so card data never reaches the project's servers, prices come from the server, payments are created with idempotency keys, signed webhooks drive fulfilment and entitlements, and a local record reconciles with the provider; plan changes, dunning, tax and invoices go through the provider's billing. Proved end to end in test mode. Use when adding checkout or payments, subscriptions, trials or plan changes, webhooks, refunds or disputes, fixing double charges or missed fulfilment, or reviewing PCI scope.
---

# Payments

Money moves at the **provider**; the app keeps a record and grants access. Three rules carry most of the safety: card data goes from the customer's browser straight to the provider (the app only ever sees tokens and IDs), the **server** decides what is charged, and **signed webhooks** are the source of truth for what happened. The browser's success redirect is a nicety, never a trigger.

**The project wins.** Use its provider, SDK, API version and existing payment tables. Facts come from the provider's docs for the account's pinned API version; detect it.

**Test mode only.** The agent uses test keys and test data. Live keys, live webhooks and live refunds are the user's to run. If the only keys available are live (`sk_live_`, a PayPal live client), stop and ask for test credentials.

## 1. Find what's already true

Read the payment code, SDK version, config and tables, and list:

- the provider, SDK and pinned API version; test keys present in the environment
- the flows in use: hosted checkout, embedded, custom elements, server-created payments, saved methods, subscriptions
- the local records: orders, payments, customers, subscriptions, entitlements, processed-event IDs
- the webhook endpoint, its signature check, the events it handles, and how it deduplicates
- what grants access or ships goods today: a webhook, the success redirect, a cron job
- where card data could touch the app: forms posting to the app, logs, error trackers

Then classify the request:

- **One-time payments:** steps 2–5 with `references/flows.md`.
- **Subscriptions:** steps 2–5 with `references/flows.md` and `references/billing.md`.
- **Change:** refunds, plan changes, a new provider, an API version upgrade. Steps 2–5 for what changes.
- **Review:** run the review list in `references/checks.md` against the code and report each finding as `<file>:<line> problem → fix`.

This step is done when the provider, API version, flows and the current fulfilment trigger are listed.

## 2. Design the states

Write down, and show the user for a new flow:

- the local record for each purchase or subscription, with its states (`pending → paid → fulfilled`, `refunded`, `disputed`; or the subscription statuses) and which provider event moves each transition
- what the customer gets at each state (access, shipment, emails), and what is taken away
- prices: which provider price or product IDs exist, and where the server reads them
- the PCI scope this flow keeps, from `references/scope.md`

## 3. Build

Following `references/flows.md`, `references/webhooks.md` and the provider's notes in `references/providers.md`:

- the server creates the checkout or payment from IDs and quantities, never from amounts the client sends, with an idempotency key
- the webhook endpoint verifies the signature on the raw body, records the event ID, and runs an idempotent handler for each event type it needs
- fulfilment and entitlements change only in webhook handlers (or a reconcile job that reads the provider), never on the redirect
- refunds and cancellations go through the provider's API and update the local record when their events arrive

## 4. Test end to end in test mode

Following `references/checks.md`: forward the provider's test webhooks to the local server, run each flow with the provider's test cards and accounts (success, decline, authentication required, async payment, refund, dispute, renewal failure), replay and reorder events, and confirm the local record and the customer's access after each.

## 5. Check scope and records

Confirm no card number, CVC or full card data appears anywhere in the app's requests, logs or database; confirm every local record matches the provider's (the reconcile check in `references/checks.md`).

Fix what fails and test again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, provider, SDK and API version
- the states and the event that drives each transition
- the webhook events handled, and how they're verified and deduplicated
- each test-mode scenario run, with the local record and access state after it
- the PCI scope and the self-assessment it points to, as a statement for the user to confirm with their acquirer
- what the user must do in live mode (keys, webhook endpoint, enabling payment methods)

A flow not run end to end with test webhooks isn't finished.
