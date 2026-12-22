# Changing a published API

Once a client outside this change depends on the API, every edit is classified before it ships. The audience from step 1 sets how strict to be: an API used only by the project's own frontend, deployed together, can change freely as long as both sides change in the same release (and old browser tabs, cached mobile builds and in-flight requests still exist, so even then prefer additive). An API used by mobile apps in the field, other teams or the public follows every rule here.

## Additive or breaking

**Additive** (safe for well-behaved clients):

- a new endpoint, method or optional query parameter
- a new optional request field, with a default that keeps the old behaviour
- a new response field
- a new error type, for a situation that used to fail some other way
- a new enum value in a **response**, only if clients were told to tolerate unknown values; otherwise treat it as breaking
- relaxing a request rule: a longer maximum, a smaller minimum, a newly optional field

**Breaking:**

- removing or renaming an endpoint, field, parameter or enum value
- changing a field's type or format (integer to string, a date's format, an ID's shape)
- making an optional request field or parameter required, or adding a new required one
- tightening validation: a shorter maximum, a new pattern, a narrower enum in requests
- changing a default, the meaning of a field, a status code, the error shape, the pagination style or the auth scheme
- changing what a response omits: a field that used to always appear now sometimes missing, or `null` where it never was

When in doubt, it's breaking.

## Shipping a breaking change

In order of preference:

1. **Don't break it.** Add the new field beside the old one, accept both, fill both, and deprecate the old one. Most renames and type changes can be done this way (expand, migrate clients, contract), exactly like a live schema change.
2. **Deprecate, then remove.** Mark the old element deprecated in the spec (`deprecated: true` on the operation, parameter or schema property), announce a removal date, and remove only after it. For deprecated endpoints, send the RFC 9745 `Deprecation` header (a structured date: `Deprecation: @1798761599`), the RFC 8594 `Sunset` header with the removal date (an HTTP date: `Sunset: Thu, 01 Jul 2027 00:00:00 GMT`), and a `Link` with `rel="deprecation"` to the migration note. Watch usage of the old element before removing it.
3. **A new version**, when the change is too broad to do field by field.

## Versioning

- Follow the project's scheme. If there is none and the audience is external, put the major version in the path (`/v1/…`): visible, cacheable and easy to route. Header or media-type versioning works too, but is harder to test in a browser and to see in logs.
- Version the whole API (`/v2/`), not single endpoints, and only for breaking changes; additive changes never need a version.
- Date-based versions (a `Version: 2026-12-01` header pinned per client) suit APIs with many external clients and frequent small breaks; they need a layer that translates old requests and responses, so adopt them only on purpose.
- Run the old version until its clients have moved, and state its end date when the new one ships.

## The migration note

Every breaking or deprecating change gets a note, in the changelog and the API docs (`jbf-docs-release` writes the changelog entry):

- what changed, and the version or date it takes effect
- who's affected, in terms a client can check ("if you send `name` on `POST /customers`…")
- the exact change to make, with a before and after request or response
- the deprecation and removal dates
