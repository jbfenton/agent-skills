# Checks

All in test mode or the sandbox, against the local server.

## Set up

1. Confirm the keys in the environment are test keys (`sk_test_`, sandbox client ID). Stop if they're live.
2. Start the app locally and forward the provider's events to it (Stripe CLI `stripe listen …`, using the secret it prints; for PayPal, a tunnel to the local server registered as a sandbox webhook URL, after asking the user, since it exposes the local server).

## Scenarios

Run each that applies, and after each record the local record's state, the customer's access, and the events received.

| Scenario | How | Expect |
|---|---|---|
| successful payment | test card that succeeds | record paid and fulfilled from the webhook, not the redirect |
| declined | declined test card | record not paid; customer sees a retry message |
| authentication required | 3DS test card; complete and fail the challenge | paid only when completed |
| async method | a delayed test method, then its success and failure events | fulfilled only on success |
| abandoned | open checkout, close it | record stays pending; reconcile or expiry handles it |
| redirect without webhook | stop forwarding, complete payment, open the success URL | page shows "confirming", grants nothing; restart forwarding and the event fulfils |
| duplicate event | resend the same event (CLI `stripe events resend <id>`, or replay the request) | handled once |
| out-of-order events | trigger update before create, or replay older events after newer ones | final state matches the provider's object |
| bad signature | post the event body with a wrong signature | `400`, nothing changes |
| tampered price | send a different price or amount from the client | rejected or charged the server's price |
| refund | refund through the app's admin path | record refunded on the event; access adjusted |
| dispute | the provider's dispute test card | dispute recorded; someone alerted |
| subscription renew, fail, recover, cancel | test clocks (Stripe) or sandbox subscriptions | access follows the status table in `billing.md` |
| plan change | upgrade and downgrade | proration as designed; entitlements change at the right time |

## Scope check

- Search the code for forms or handlers that accept card fields, and for `card`, `cvc`, `cvv`, `pan` in log statements and schemas: none.
- Load the checkout page and confirm the card fields are the provider's iframes or hosted page, and list the third-party scripts on it.
- Search logs from the test run for card numbers (`4242`), CVCs and full webhook bodies: none.

## Reconcile check

Run the reconcile job against test data: list the provider's recent objects and compare with local records. Every local record in a final state matches the provider; mismatches are reported.

## Review list

- No card data reaches the app; payment fields are hosted or provider iframes; checkout pages load few, controlled scripts.
- Prices and amounts come from the server's catalog or the provider's price IDs; client-sent amounts are ignored.
- Every create, capture and refund call carries an idempotency key derived from the app's record.
- The webhook endpoint verifies signatures on the raw body, keeps the default tolerance, deduplicates by event ID, answers fast and queues the work.
- Handlers are idempotent and order-independent, fetching current objects where state matters.
- Fulfilment and access change only from webhooks or reconciliation, never from the success redirect.
- Records link both ways (app ID in provider metadata, provider IDs on app records); one provider customer per user or tenant.
- Subscriptions map to entitlements checked on the server; statuses map to access as the user decided.
- Billing logic (proration, retries, tax, invoices) uses the provider's features.
- Keys: secret keys server-side from config, restricted where possible, never live in development; one webhook secret per endpoint.
- The API version is pinned, and the webhook endpoint's version matches the code's expectations.
- A reconcile job exists for missed webhooks and stuck records.
