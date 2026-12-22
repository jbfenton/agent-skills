# Checks

## Lint

Run the project's linter on the spec. If it has none, run Spectral with the built-in OpenAPI rules (`npx @stoplight/spectral-cli lint openapi.yaml`, with `.spectral.yaml` containing `extends: ["spectral:oas"]`) and tell the user you added the config. For code first, regenerate the spec first, and confirm the committed file matches the generated one.

Fix every error. Warnings are fixed or listed with a reason.

## Diff (every Change)

Get the deployed version of the contract (the spec at the tag of the deployed release, or regenerated from it) and diff:

```sh
# <tag>: the tag of the release that's deployed; <spec-path>: the spec's path from the repo root
git show <tag>:<spec-path> > /tmp/openapi-base.yaml
oasdiff breaking /tmp/openapi-base.yaml <spec-path> --fail-on ERR
```

`oasdiff` is installed through Go, Homebrew or Docker, not npm; if none is available, ask before installing, or classify each change by hand from `git diff` of the spec with `evolution.md`. For each change the diff reports, the reply states whether it's breaking and its plan. A breaking change with no plan fails the check.

## Coverage

For every operation, confirm in the spec:

- an `operationId`, a summary, and a tag
- every error response it can return, using the shared Problem Details schema
- a request example and a success response example
- the security requirement (or an explicit `security: []` for public endpoints)
- pagination params and a page wrapper on every collection

## Review list

Use this for the Review branch and as a last pass on your own work.

- **Shape:** resources are nouns clients would use; nothing exposes storage (join tables, internal flags, sequential IDs on public APIs).
- **Consistency:** one casing, one error shape, one pagination style, one date format, one ID format across the API.
- **Methods:** every `GET` is safe; `PUT` and `DELETE` are idempotent; creates and payments accept an idempotency key.
- **Status codes:** narrowest true code; `201` with `Location` for creates; `404` where existence would leak; no `200` with an error body.
- **Errors:** Problem Details (or the project's shape) everywhere, field errors with pointers, no internals.
- **Collections:** paginated with a default and a maximum; sort has a unique tiebreaker.
- **Concurrency:** resources that two clients can edit support `ETag` and `If-Match`.
- **Auth:** every operation declares its security; authorization failures don't reveal other tenants' data.
- **Evolution:** every breaking change has a version or deprecation plan and a migration note; deprecated elements are marked in the spec and send `Deprecation` and `Sunset` headers.
- **Docs:** descriptions explain units, defaults and side effects; examples use realistic values.
