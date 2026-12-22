# Versions and commit conventions

## Semantic versioning (2.0.0)

`MAJOR.MINOR.PATCH`:

- **MAJOR** for a breaking change.
- **MINOR** for new features that don't break anything.
- **PATCH** for fixes that don't break anything.

The highest change decides the bump. Under `0.y.z` the project is in initial development and anything may change; many projects treat a minor bump there as breaking, so follow what the project has done before and say so.

Apps and services that nobody depends on as a library often use calendar versions or build numbers instead; follow the project.

## What counts as breaking

A change is breaking when a consumer who upgrades without changing anything can fail. For libraries and APIs:

- removing or renaming anything public: an export, function, option, flag, endpoint, field, event, environment variable
- changing a type, a return shape, a default, or the meaning of a value
- requiring something new: a parameter, a config key, a newer runtime or peer dependency
- tightening validation so input that worked is now rejected
- changing behaviour people rely on even if it wasn't documented (ordering, error types, timing), when you know they rely on it

Not breaking: adding optional things, fixing behaviour that contradicted the docs (still call it out), internal changes. When in doubt, call it breaking and say why in the reply.

## Conventional Commits (1.0.0)

When the project uses them, commit messages (or PR titles, with squash merges) look like:

```
feat(export): add CSV export from the Orders page
fix(cart): stop double rounding multi-currency totals
feat(api)!: return a stream from exportOrders

BREAKING CHANGE: exportOrders() returns an async iterable instead of an array.
```

- `feat` maps to a minor bump, `fix` to a patch; `!` after the type or scope, or a `BREAKING CHANGE:` footer, to a major bump.
- Other common types (`docs`, `refactor`, `test`, `chore`, `ci`, `perf`, `build`) don't bump by themselves and usually stay out of user-facing notes.
- A scope names the area, from a list the project agrees.

Tools read these messages to choose the version and draft the changelog, so a wrong type ships a wrong version. Check the diff behind each `feat`, `fix` and `!` before trusting it.
