# Webhooks

Webhooks are how the provider tells the app what happened. Treat them as the source of truth, and assume every one can arrive twice, late, or out of order.

## The endpoint

```ts
// Express shown; the raw body is what matters
app.post("/webhooks/stripe", express.raw({ type: "application/json" }), async (req, res) => {
  let event;
  try {
    event = stripe.webhooks.constructEvent(req.body, req.header("stripe-signature")!, config.STRIPE_WEBHOOK_SECRET);
  } catch {
    return res.status(400).send("bad signature");
  }
  await db.transaction(async (tx) => {
    const fresh = await tx.processedEvents.insertIfAbsent(event.id); // unique constraint on event ID
    if (fresh) await tx.outbox.add("stripe-event", { id: event.id, type: event.type });
  });                                                                // both or neither: no lost events
  res.sendStatus(200);
});
```

- **Verify the signature on the raw bytes.** A body parser that turns JSON into an object before verification breaks the signature; mount the raw parser on this route only (`express.raw`, the `fastify-raw-body` plugin or a content-type parser with `parseAs: 'buffer'` in Fastify, `await request.body()` in FastAPI, `Request.Body` read as a string in ASP.NET Core, `await req.text()` in a Next.js route handler). Keep the libraries' default timestamp tolerance (Stripe's is five minutes) so old captured requests can't be replayed.
- **Use the SDK's verification helper** for the installed version (Stripe: `constructEvent` / `construct_event` / `EventUtility.ConstructEvent`, or the thin-event parser on newer setups; PayPal: the verify-webhook-signature API or its documented self-verification). Never accept unsigned events, and never skip verification in production "temporarily".
- **Answer fast.** Return `2xx` within seconds; do the work in a job. Providers retry failed deliveries for days (Stripe for up to three days in live mode; PayPal 25 times over three days), so a slow or crashing handler produces a storm of retries.
- **Deduplicate** by event ID in a table with a unique constraint, so a duplicate delivery is a no-op. Record the event and queue its job in one transaction (an outbox the worker drains), or record it only after the job succeeds; an event marked processed whose job never ran is lost, because the provider's retry now looks like a duplicate.
- **One secret per endpoint and environment,** from config. The Stripe CLI prints a separate secret for local forwarding.
- Exempt the route from CSRF protection and auth middleware; the signature is its auth. Keep it out of request-body logging.

## Handlers

- **Idempotent:** handling the same event twice leaves the same state. Upserts keyed by the provider's IDs; state transitions that ignore an event when the record is already past that state.
- **Order-independent:** a `subscription.updated` can arrive before `subscription.created`. Don't trust the event's position or `created` time; when state matters, fetch the current object from the provider's API and apply that.
- **Only the events you need.** Subscribe the endpoint to the specific event types the handlers use, not all events.
- **Thin versus snapshot events (Stripe):** newer Stripe event destinations can send thin events that carry IDs only; the handler fetches the object. Either way, fetching current state is the safe pattern for anything that grants access.

Typical Stripe events:

| Event | Handler |
|---|---|
| `checkout.session.completed` | if `payment_status` is `paid`, mark the order paid and fulfil; if unpaid (async method), wait |
| `checkout.session.async_payment_succeeded` / `…_failed` | fulfil, or mark failed and tell the customer |
| `invoice.paid` | subscription period paid: extend access |
| `invoice.payment_failed` | renewal failed: mark past due, notify (the provider's dunning emails may already do this) |
| `customer.subscription.updated` / `.deleted` | sync status, plan and period end; revoke access when it ends |
| `entitlements.active_entitlement_summary.updated` | sync the customer's features, if using Stripe Entitlements |
| `charge.refunded`, `charge.dispute.created` | record refund or dispute; adjust access |

PayPal equivalents: `CHECKOUT.ORDER.APPROVED`, `PAYMENT.CAPTURE.COMPLETED`, `PAYMENT.CAPTURE.DENIED`, `PAYMENT.CAPTURE.REFUNDED`, and `BILLING.SUBSCRIPTION.*` for subscriptions. Check the names against the provider's event list.

## Reconciliation

Webhooks can be missed (an outage longer than the retry window, a misconfigured endpoint). A scheduled job compares recent local records in non-final states with the provider's objects (list sessions, payments or subscriptions changed in the last day) and applies any difference, through the same handlers. It also catches records stuck in `pending`. Report mismatches; don't silently overwrite manual corrections.
