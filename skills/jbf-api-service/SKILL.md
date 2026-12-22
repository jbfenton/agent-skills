---
name: jbf-api-service
description: Builds and changes HTTP services in the project's framework (Fastify, Express, Hono, NestJS, Next.js route handlers, FastAPI, ASP.NET Core) with input validated at the boundary, errors mapped to the contract in one place, thin handlers over a service layer, typed config, health checks and structured logs, and proves every endpoint with in-process tests and a run against the local server. Use when creating a backend service or API, adding or changing an endpoint, route handler or middleware, fixing error handling, validation or config, or when an endpoint returns the wrong status or shape.
---

# API service

A service is the contract (from `jbf-api-design`, or the existing spec) made real. Every request crosses one **boundary** where untrusted input becomes typed data or a `4xx`, and every failure leaves through one **error mapper** that turns it into the contract's error shape. Between them, handlers are **thin**: they parse, call a service function that holds the rules, and shape the response.

**The project wins.** Its framework, layout, validation library, error format, config loader, logger and test setup beat anything here. Facts about a framework come from its docs; detect the installed versions, because several of these frameworks changed majors recently.

## 1. Find what's already true

Read the package or project file, the entry point, a few existing endpoints end to end, and the tests, and list:

- the language, framework and version (`package.json`, `pyproject.toml`, `*.csproj`)
- the layout: where routes, services, data access and models live, and how a request flows through them
- the validation library and where validation happens; the error handler and the error body it returns
- config: how settings and secrets are loaded and checked
- logging, request IDs, health endpoints, and outbound HTTP clients
- the test runner and how existing endpoint tests call the app
- the contract the service must match: a spec file, a generated spec, or the existing responses

Then classify the request:

- **New service:** steps 2–5; set up the operational basics in `references/operations.md` as part of step 3.
- **New endpoint:** steps 2–5, copying the shape of the nearest existing endpoint.
- **Change:** steps 2–5; if the request or response changes, classify it with `jbf-api-design` first.
- **Review:** run the review list in `references/checks.md` against the code and report each finding as `<file>:<line> problem → fix`.

This step is done when the framework and version, the layout, and the contract are listed.

## 2. Read the framework reference

Read `references/structure.md`, then the framework's file:

| Framework | Reference |
|---|---|
| Fastify | `references/node.md`, `references/fastify.md` |
| Express | `references/node.md`, `references/express.md` |
| Hono | `references/node.md`, `references/hono.md` |
| NestJS | `references/node.md`, `references/nestjs.md` |
| Next.js route handlers | `references/node.md`, `references/nextjs.md` |
| FastAPI | `references/fastapi.md` |
| ASP.NET Core | `references/dotnet.md` |

For a new Node service with no framework chosen: an API that only serves the project's own Next.js app belongs in that app's route handlers; a standalone service uses Fastify. Say which you chose and why.

## 3. Build

For each endpoint, in the project's pattern:

- **Boundary:** a schema for the body, query, path params and any headers used, rejecting bad input with the contract's validation error.
- **Handler:** parse, check permission, call the service, return the contract's status and body.
- **Service:** the rules, independent of HTTP: plain arguments in, a result or a typed domain error out.
- **Data access:** through the project's ORM or query layer, with transactions where several writes must succeed together.
- **Errors:** domain errors mapped to statuses in the central error handler, not in each handler.

## 4. Test in process

Write tests that call the app through the framework's in-process client (no network, no port), following the framework reference and `references/checks.md`. Each endpoint gets at least: success, validation failure, not found (where it takes an ID), unauthenticated or forbidden (where it's protected), and conflict (where state can conflict). Assert the status, the body shape and the headers the contract names.

Run the whole suite, not just the new tests.

## 5. Run it

Start the service locally with the project's dev command, call each new or changed endpoint (`curl -i`), and compare status, headers and body with the contract. For a generated spec, regenerate it and diff it against the committed one; the diff should contain exactly the intended change.

Run things only locally. Calls to a deployed environment, or to third-party APIs the service wraps, are read-only and only after asking. If the service needs a database or another service you can't start locally, stop and ask whether to start it (Docker, the dev setup) or finish with in-process tests only.

Stop the server you started when you're done with it. Fix what fails and run again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, the framework and version, and the files changed
- each endpoint with its tests and their results, naming the error cases covered
- the local run: the requests made and the statuses returned
- the spec diff (generated or hand-written), or a statement that the contract didn't change
- anything not verified, and why

An endpoint without an in-process test, or that was never called on a running server, isn't finished.
