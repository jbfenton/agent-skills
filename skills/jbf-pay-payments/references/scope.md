# PCI scope

PCI DSS (version 4.0.1 on 2026-12-22) applies to anyone who accepts cards. The goal for an app is the smallest **scope**: card data never touches its servers, so its yearly self-assessment is the shortest one. This file is engineering guidance, not a compliance determination: which self-assessment questionnaire (SAQ) applies is confirmed by the user with their acquirer or the provider's compliance docs.

## What keeps scope smallest

- **Fully hosted or iframe payment fields** (provider-hosted page, embedded checkout, the provider's element iframes): the browser sends card data directly to the provider. This is what the lightest questionnaire (SAQ A) is designed for.
- The pages that load the payment fields still matter: an attacker who changes the page's scripts could overlay a fake form. Keep those pages' scripts few and controlled (a Content Security Policy, subresource integrity where possible, no tag managers injecting arbitrary scripts on checkout). The SAQ A eligibility criteria changed for script protection in recent years; check the current SAQ A document for what the merchant must confirm.
- **A direct post or JavaScript form** where card data passes through the app's page code (not an iframe) moves to a heavier questionnaire (SAQ A-EP).
- **Card data on the app's servers** in any form (even passing through a proxy) is full scope (SAQ D). Avoid it.

## Never store, never log

- Never store the CVC, full magnetic stripe or chip data, or PINs after authorisation, in any form, encrypted or not.
- The app has no reason to see a full card number. Store only the provider's IDs and display fields: brand, last four digits, expiry month and year, and the cardholder name if the provider returns it.
- Configure logging, error tracking and analytics so request bodies from payment pages are never captured, and check that no field named like `card`, `cvc`, `cvv`, `pan` or `number` is logged.
- Session replay and heatmap tools on checkout pages are excluded or masked.

## Keys

- Secret keys only on the server, in the environment or a secrets manager; publishable keys in the client.
- Restricted keys (Stripe) with only the permissions the server needs.
- Webhook secrets per endpoint.
- Live keys never in development, CI, logs or the repository. Rotate on any suspected exposure.

## What the reply states

The flow used, whether any card data could touch the app, the scripts loaded on payment pages, and the questionnaire this design is aimed at, as a statement for the user to confirm.
