# Subscriptions and billing

Build billing on the provider's billing product (Stripe Billing, PayPal Subscriptions). Proration, retries, invoices, receipts, tax and the customer portal are hard to get right and already built; the app's job is to map subscription state to **entitlements**.

## Catalog

- Products and prices live at the provider (one price per plan, interval and currency), referenced in the app by ID or lookup key from config, never by amount.
- Changing a price means creating a new price and moving subscribers deliberately; existing prices are immutable.
- Free plans usually need no subscription at the provider; record them locally.

## State

Store per customer (user or tenant): the provider customer ID, the subscription ID, its status, the price or plan, the current period end, and `cancel_at_period_end`. Update only from webhooks and the reconcile job.

Stripe subscription statuses, and what access they usually mean (confirm the product's rules with the user):

| Status | Meaning | Access |
|---|---|---|
| `trialing` | in a trial | yes |
| `active` | paid | yes |
| `incomplete` | first payment needs action; expires after about a day | no, or limited |
| `incomplete_expired` | first payment never completed | no |
| `past_due` | a renewal failed; retries in progress | yes during the grace period, then limited |
| `unpaid` | retries exhausted, subscription kept | no |
| `canceled` | ended | no (with `cancel_at_period_end`, the status stays `active` until the period ends, so access lasts until then) |
| `paused` | paused (trial ended without a method, or paused through the pause API) | no |

Pausing only payment collection (`pause_collection`) leaves the status `active` and the customer keeps access; decide with the user whether that case limits access.

## Entitlements

Code checks features, not plans: `can(tenant, "feature:sso")`, not `plan === "enterprise"`. A table (or the provider's entitlements feature, such as Stripe Entitlements, synced by webhook) maps the subscription's plan to features and limits (seats, projects, usage caps). Then plan changes, grandfathered plans and one-off grants are data changes.

Check entitlements on the server, in the same policy layer as permissions (`jbf-auth-access`).

## Lifecycle

- **Trials:** with or without a payment method up front; decide what happens at trial end (charge, pause, or cancel) and set it at the provider. Send the reminder the provider offers or your own before the first charge.
- **Upgrades and downgrades:** through the provider's subscription update with its proration setting (charge or credit the difference now, at the next invoice, or none). Upgrades usually take effect now; downgrades often at period end, so the customer keeps what they paid for. Enforce new limits when the downgrade takes effect, not before.
- **Seats:** quantity on the subscription item, updated when members are added or removed, with the proration rule stated.
- **Usage-based:** report usage to the provider's metering (Stripe meters) with an idempotency identifier per usage record, and reconcile totals.
- **Cancellation:** at period end by default (`cancel_at_period_end`), immediately on request; access ends with the `deleted` event or the period end.
- **Failed renewals (dunning):** turn on the provider's retry schedule and emails (Stripe's Smart Retries and customer emails); the app sets the grace-period policy and shows a banner asking the customer to update their method.
- **Customer portal:** the provider's hosted portal (Stripe customer portal) for updating methods, viewing invoices and cancelling, configured to allow only the changes the product supports.

## Tax and invoices

Use the provider's tax calculation (Stripe Tax with `automatic_tax`) or a merchant of record rather than computing VAT and sales tax by hand. The app collects what tax needs (billing address, tax IDs for businesses) through the provider's UI. Invoices and receipts come from the provider; store their IDs and links, not copies.
