---
name: jbf-api-design
description: Designs and changes HTTP API contracts (resources, operations, request and response shapes, Problem Details errors, pagination, idempotency, versioning) in an OpenAPI document that is linted and diffed so every breaking change is caught before it ships; GraphQL schemas too. Use when designing a new API or endpoint, changing a request or response, adding versioning or deprecation, writing or fixing an OpenAPI spec, reviewing an API design or diff, or when a change broke clients.
---

# API design

An API is a **contract**: the promise every client codes against. It is designed from the tasks clients need to do, not from the tables behind it, and it is written down in a spec (OpenAPI for HTTP, the schema for GraphQL) that is the reviewable source of truth. Once anyone outside the change depends on it, every edit is **additive** or **breaking**, and a breaking change ships only with a version or a deprecation plan.

**The project wins.** Its existing conventions (casing, error shape, pagination style, versioning, ID format) beat anything here, even where this skill would choose differently; consistency across one API matters more than any single rule. Facts about a tool come from its docs; detect the installed versions.

## 1. Find what's already true

Read the routes, any spec files (`openapi.yaml`, `openapi.json`, `*.graphql`), the framework's spec generation, linter config (`.spectral.yaml`, `redocly.yaml`) and a few existing endpoints, and list:

- whether the spec is written by hand (**spec first**) or generated from code (**code first**), and where it lives
- the conventions in use: path and field casing, the error body, pagination, filtering and sorting params, date and ID formats, auth scheme
- the versioning scheme, if any, and how deprecation has been done before
- who calls the API: the project's own frontend or mobile app, other internal services, partners, the public. The wider the audience, the stricter the breaking-change rules.
- the linter and breaking-change tool in CI, if any

Then classify the request:

- **Design:** a new API or new endpoints. Steps 2–4.
- **Change:** alter existing endpoints. Steps 2–4, with `references/evolution.md` deciding how each change ships.
- **Review:** an API design, spec or diff someone wrote. Run step 4's checks and review list against it and report each finding as `<file>:<line> problem → fix`.

This step is done when the spec source, the conventions and the audience are listed.

## 2. Model the operations

List the client's **tasks** first ("show a customer's open orders, newest first", "cancel an order that hasn't shipped"), then the resources and operations that serve them, following `references/resources.md`. Show the user an operations table before writing the spec:

| Method | Path | Task | Success | Errors |
|---|---|---|---|---|

For GraphQL, list the queries and mutations instead, following `references/graphql.md`.

## 3. Write the contract

Write or change the spec, following the project's conventions, then `references/shapes.md` for bodies, errors, pagination, idempotency and headers, and `references/openapi.md` for the document itself. For code first, change the code annotations or models, regenerate, and commit the generated file so the contract change shows in review; building the handlers behind them is `jbf-api-service`.

For a Change, classify every edit with `references/evolution.md` and write the plan for each breaking one: a new version, or a deprecation with a date and a migration note.

## 4. Check

Follow `references/checks.md`: lint the spec, diff it against the deployed version for a Change, confirm every operation has its error responses and examples, and run the review list.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (Design, Change or Review), the spec source and the audience
- the operations table
- the spec diff, or the path of the changed spec
- the lint result, with the command run
- for a Change: every breaking change the diff found, each with its version or deprecation plan and migration note; or a statement that the diff found none

A contract that wasn't linted, or a Change that wasn't diffed, isn't finished.
