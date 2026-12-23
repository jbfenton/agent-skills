# Providers

## Stripe

Checked against the docs on 2026-12-22; the current API version then was `2026-12-16.endive`.

- **API versions** are named `YYYY-MM-DD.codename`. The account has a default; requests can pin one with the `Stripe-Version` header; the Node, Python, Ruby and PHP SDKs pin the version current at their release (override with `apiVersion` in Node, `stripe.api_version` in Python); the Java, Go and .NET SDKs are tied to their library version. **Webhook endpoints have their own API version**, set when created. Upgrading the version is a Change: read the changelog between the two versions, upgrade in test mode, and update the webhook endpoint's version with the code.
- **Keys:** `sk_test_` / `pk_test_` in development; restricted keys (`rk_`) for servers that need only some permissions.
- **Checkout Sessions** for most payment and subscription flows; **Payment Intents** and **Setup Intents** for the lower-level paths; **Billing** for subscriptions, invoices, Smart Retries and the customer portal; **Stripe Tax** via `automatic_tax`; **Entitlements** for features per product; **Connect** for marketplaces.
- **Idempotency:** `Idempotency-Key` on `POST` requests (up to 255 characters; keys are removed after at least 24 hours). The SDKs take it as a request option.
- **Test cards:** `4242 4242 4242 4242` (succeeds), `4000 0000 0000 0002` (declined), `4000 0000 0000 9995` (insufficient funds), `4000 0025 0000 3155` (requires authentication unless set up for off-session), with any future expiry and any CVC. In server-side tests, use test payment method IDs such as `pm_card_visa` instead of card numbers.
- **CLI:** `stripe login`, then forward events to the local server and print the local webhook secret. The forwarding flags changed with event destinations; check `stripe listen --help` for the installed version (the docs show `stripe listen --all-snapshot --forward-to localhost:4242/webhook` for snapshot events and `--forward-thin-to` with `--thin-events` for thin events, CLI 1.51+). `stripe trigger payment_intent.succeeded` (and other event names) sends test events.
- **Test clocks** simulate time for subscriptions (trial end, renewals, failed renewals) without waiting.

## PayPal

- **Orders v2 REST API:** the server creates an order (`POST /v2/checkout/orders`) with amounts it computes, the buyer approves in PayPal's UI (the JavaScript SDK, v6 at the time of writing), and the server captures it (`POST /v2/checkout/orders/{id}/capture`) and records the capture ID. Capture on the server, never trust a client-side capture result.
- **Idempotency:** the `PayPal-Request-Id` header on create and capture.
- **Webhooks:** subscribe in the developer dashboard per app; verify each with `POST /v1/notifications/verify-webhook-signature` (transmission headers plus your webhook ID) or the documented self-verification with the certificate; retries are 25 attempts over three days. Sandbox mock events can't be verified by postback, so test with real sandbox transactions.
- **IPN** is PayPal's older notification mechanism; new integrations use REST webhooks.
- **Subscriptions:** plans and products through the Subscriptions API, with `BILLING.SUBSCRIPTION.*` events.
- **Sandbox:** separate sandbox app credentials and sandbox buyer and seller accounts from the developer dashboard.

## Others

Follow their docs with the same rules: hosted fields, server-side amounts, idempotency, signed webhooks, reconciliation. Adyen for large or multi-region acquiring; Paddle, Lemon Squeezy or Stripe Managed Payments as merchants of record that handle global tax; app store billing (Apple, Google) is mandatory for digital goods sold inside mobile apps in many cases, with its own server notifications.
