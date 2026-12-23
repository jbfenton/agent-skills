# Consent and tracking

## When consent is needed

- **Storing or reading anything on the user's device** (cookies, local storage, device fingerprints) needs consent in the EU unless it's strictly necessary for the service the user asked for (ePrivacy Directive Art. 5(3)): sign-in sessions, a basket, load balancing, security, and remembering the consent choice itself are exempt; analytics, advertising, session replay and most third-party embeds are not. Check the current text and the national regulator's guidance; EU reforms to these rules have been proposed.
- **UK:** the Data (Use and Access) Act 2025 changed the rules from 5 February 2026: besides strictly necessary storage, first-party analytics used only to improve the service, and remembering appearance preferences, can run without consent if users are clearly told and given a simple, free way to object. Advertising and cross-site tracking still need consent.
- **Processing based on consent** (GDPR Art. 6(1)(a)), such as marketing emails, needs a consent that is specific, informed, unambiguous and freely given, and withdrawing it must be as easy as giving it (Art. 7).
- **US:** opt-out rather than opt-in for most tracking, but "sale" or "sharing" for advertising must stop on opt-out and on a Global Privacy Control signal.

## Building it right

- **Nothing loads before consent.** Analytics, pixels, session replay and embeds that set cookies or fingerprint are not in the page until their category is accepted. Loading the script and "not sending" isn't enough; most send on load. Use the consent tool's gating (Google Consent Mode only adjusts Google tags), or load scripts dynamically after consent.
- **Equal choices:** "Accept all" and "Reject all" on the first layer, equally easy; no pre-ticked categories; the site works after rejecting.
- **Per purpose:** categories (analytics, marketing, functional), each switchable; marketing email consent separate from terms acceptance.
- **Record consent:** who (user ID or a consent ID cookie), what was shown (version of the text and categories), the choice, and when. Re-ask when purposes change.
- **Withdrawal:** a persistent link (footer "Cookie settings", account privacy settings) reopens the choices; withdrawing stops loading and deletes the cookies the app can delete.
- **Honour GPC:** read `navigator.globalPrivacyControl` or the `Sec-GPC: 1` header and treat it as an opt-out of sale and sharing (and as a reject for advertising categories).
- Server-side tracking and APIs that receive events follow the same consent state; moving tracking to the server doesn't remove the need for consent.
