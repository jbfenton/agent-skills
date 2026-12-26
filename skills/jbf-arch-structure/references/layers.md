# Layers and ports

Clean, hexagonal and onion architecture share one idea: **business rules don't depend on delivery or storage.** The HTTP framework, the ORM and the queue client depend on the core; the core depends on nothing but the language. The layers and interfaces are the price of that idea, so pay it only where the idea earns something.

## When a core with ports pays off

- The module has **real rules**: pricing, eligibility, state machines, scheduling, money movement. Tests for those rules should run in milliseconds without a database or a server.
- It calls an **external system** that tests must fake (a payment provider, a mailer, another service) or that may be swapped.
- Several **entry points** run the same logic (HTTP, a queue consumer, a CLI, a scheduled job).

## When it doesn't

- CRUD: validate, save, return. A handler that calls the ORM or a query function directly is the right shape; wrapping it in a use case, a repository interface and a mapper adds files without adding rules.
- An interface with one implementation and no test double, created "in case".
- Mapping layers that copy the same fields between identical types.

Mixed modules are normal: a core for the parts with rules, direct queries for the rest. Reads in particular can skip the domain and query the database for exactly what the screen needs.

## The shape when it pays off

```
billing/
  domain/        # entities, value objects, rules; imports nothing outside domain/
  application/   # use cases: load, call the domain, save, publish; depends on domain/ and ports
  ports.ts       # interfaces the application needs: InvoiceStore, PaymentGateway, Clock
  adapters/      # Postgres InvoiceStore, Stripe PaymentGateway; implement the ports
  http.ts        # routes: request in, use case, response out
  index.ts       # the module's public surface
```

- **Ports** are defined by what the core needs, in its words (`PaymentGateway.charge(invoice)`), not by the vendor's API.
- **Adapters** translate both ways and keep vendor types out of the core. An adapter for another module or a legacy system that speaks a different model is an anti-corruption layer: the translation lives in one place.
- **Wiring** happens at the edge (the composition root, the framework's DI container), not inside the core.
- **Value objects** (Money, EmailAddress, DateRange) validate on construction, so an invalid one can't exist.
- **Aggregates** are the units the core loads, changes and saves as a whole, with their rules checked inside. Keep them small; refer to other aggregates by ID. One transaction changes one aggregate where practical; cross-aggregate effects go through events or a use case that owns the transaction.

## Keeping frameworks out of the core

- No ORM decorators, HTTP types, framework request objects or validation-library types in `domain/`. The ORM model lives in the adapter, and the adapter maps rows to domain objects.
- Validation of input shape happens at the edge (the request schema); business rules live in the domain.
- Time, randomness and IDs come through ports or parameters (`Clock`, `IdGenerator`), so tests control them.

## Tests per layer

- Domain: plain unit tests, no fakes needed.
- Application: in-memory adapters for the ports (an `InMemoryInvoiceStore`), asserting outcomes, not calls.
- Adapters: integration tests against the real thing locally (the database in a container, the provider's test mode).
- A few end-to-end tests through HTTP.

A use-case test that needs a database means a dependency leaked into the core.
