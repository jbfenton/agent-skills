# Payment flows

## Pick the most hosted flow that fits

| Flow | Card data touches | Effort | Use when |
|---|---|---|---|
| **Hosted payment page** (Stripe Checkout full page, PayPal's hosted buttons and pages) | the provider's page only | lowest | the default for one-time payments and subscriptions |
| **Embedded** (Stripe Checkout embedded, PayPal JS SDK buttons) | the provider's iframe on your page | low | the payment must stay inside your page |
| **Custom elements** (Stripe Elements on a Checkout Session or Payment Intent, PayPal card fields) | the provider's iframes inside your own form | medium | full control of layout; still no card data on your server |
| **Server-only payments** with your own card form | your server | highest | never: it puts the whole app in full PCI scope |

Stripe recommends Checkout Sessions for most integrations, including custom UIs, because they handle line items, discounts, tax, shipping and saved methods; Payment Intents directly are the lower-level path where the app computes those itself. Check the current `ui_mode` values in the API reference for the pinned version (on 2026-12-16 they were `hosted_page`, the default, `embedded_page`, `elements` and `form`).

## Server-created, from IDs

The client sends what it wants (product or price IDs, quantities, a plan); the server looks up prices (from the provider's Price objects or the app's catalog), applies discounts and checks stock, then creates the session or order. An amount from the request body is never charged.

```ts
// POST /checkout   body: { priceId, quantity }
const body = CheckoutBody.parse(req.body);                  // quantity: positive integer, capped
const price = allowedPrices.get(body.priceId);              // reject unknown IDs
if (!price) throw new ValidationError("Unknown price");
const order = await db.orders.create({ userId: caller.id, priceId: price.id, quantity: body.quantity, status: "pending" });
const session = await stripe.checkout.sessions.create({
  mode: "payment",
  line_items: [{ price: price.id, quantity: body.quantity }],
  client_reference_id: order.id,
  metadata: { orderId: order.id },
  customer: await stripeCustomerFor(caller),                 // reuse one provider customer per user
  success_url: `${config.APP_URL}/orders/${order.id}?checkout=done`,
  cancel_url: `${config.APP_URL}/cart`,
}, { idempotencyKey: `checkout:${order.id}` });
await db.orders.update(order.id, { checkoutSessionId: session.id });
```

- **Link the records both ways:** your order ID in the provider's metadata or reference field, and the provider's IDs on your record.
- **One provider customer per app user** (or per tenant for business accounts), stored on the user, so saved methods and history stay together.
- **Idempotency keys** on every create call that could be retried (Stripe's `Idempotency-Key`, kept at least 24 hours; PayPal's `PayPal-Request-Id`). Derive the key from your own record's ID so a retry of the same logical action reuses it.

## Success page

The success page shows the state of your record. When it isn't paid yet (the webhook hasn't arrived), it says "confirming your payment" and polls your own endpoint, or reads the session from the provider to show progress; it never marks anything paid. Stripe Checkout waits up to 10 seconds for the endpoint to answer `checkout.session.completed` before redirecting, so usually the record is already updated; it doesn't wait for organisation-level endpoints or when events come through the Stripe CLI, so local tests see the "confirming" state.

## Strong customer authentication

In the EEA, the UK and elsewhere, many card payments need 3-D Secure. Hosted pages and elements handle the challenge; the app handles the `requires_action` state (Payment Intents), off-session payments that fail for authentication (email the customer a link to complete), and test cards that require authentication.

## Asynchronous methods

Bank debits, bank transfers and some wallets settle days later. The session completes as "unpaid" and a later event says succeeded or failed (Stripe's `checkout.session.async_payment_succeeded` and `…_failed`). Fulfil on success, and decide with the user whether to grant anything provisionally.

## Saving methods for later

Use the provider's setup flow (Stripe Setup Intents or Checkout in `setup` mode; PayPal vaulting) to save a method with the customer's consent, then charge off-session with the saved method's ID. Store only the provider's IDs and display fields (brand, last four, expiry month and year).

## Refunds and disputes

- Refunds through the provider's API, with an idempotency key, by someone with the permission (`jbf-auth-access`). The local record moves when the refund event arrives.
- Disputes (chargebacks) arrive as events; record them, alert someone, and decide what happens to access. Evidence is submitted in the provider's dashboard or API.

## Marketplaces and merchant of record

- Paying out to other parties (sellers, creators) uses the provider's platform product (Stripe Connect, PayPal's platform APIs), with onboarding and KYC done by the provider.
- Selling globally without handling sales tax, VAT and invoicing yourself: a merchant of record (Paddle, Lemon Squeezy, Stripe Managed Payments) takes on tax and compliance. It's a business decision for the user, with fees and constraints.
