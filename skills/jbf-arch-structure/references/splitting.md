# Splitting into services

A separate service turns function calls into network calls, one transaction into several, one deploy into many, and one place to debug into a distributed trace. Make that trade only for a reason the monolith can't answer.

## Reasons that justify a split

- **Independent teams** blocked by each other's deploys or releases, after modular boundaries are already in place.
- **Different scaling or runtime needs:** a CPU-heavy or bursty workload (image processing, ML inference) that would starve the rest, or a different language or runtime.
- **Isolation of failure or risk:** a component whose crash or security exposure must not take the core down (untrusted code execution, a payments boundary with a smaller audit scope).
- **Different release or compliance cadence** imposed from outside.

Not reasons on their own: "microservices are best practice", code size, wanting clean boundaries (a modular monolith gives those), or one team wanting a new stack.

## Costs to state

- Network calls that fail, time out and need retries, idempotency and circuit breakers (`jbf-arch-distributed`).
- No cross-service transactions: consistency becomes eventual, multi-step changes become sagas.
- Data duplication and sync; reports that need data from several services.
- Contracts and their versioning between teams (`jbf-api-design` for HTTP, message contracts in `jbf-arch-distributed`).
- Operations: deploys, config, monitoring, tracing and on-call per service.
- Local development: running several services to test one flow.

Write the reasons and costs for the user; the split is their decision.

## Choosing the line

Split along a module boundary that already holds in the monolith: one with its own tables, a small surface, few synchronous calls in and out, and a boundary check that passes. If the module can't be isolated inside the monolith, it won't work as a service either. A service that must call another synchronously for most requests, or that shares its database, is a distributed monolith: worse than either.

## The strangler route

1. Enforce the module's boundary in the monolith; route every caller through its surface.
2. Give it its own data: move its tables to a separate schema, remove cross-module joins and foreign keys, and replace other modules' reads with calls or events.
3. Stand the service up behind the same surface: the monolith's module becomes a client that calls the service.
4. Route traffic gradually (a flag or a proxy), comparing results where practical, with a way back.
5. Migrate the data, then remove the old code from the monolith.

Each step ships and runs on its own. New features in the capability go to the new service once step 3 is done.

## Merging back

Services that always change and deploy together, call each other on every request, or share a database are often better merged into one deployable with module boundaries. That's a legitimate outcome of a review.
