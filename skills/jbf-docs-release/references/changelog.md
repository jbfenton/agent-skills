# Changelog entries

## Format

With no existing format, use Keep a Changelog 1.1.0: newest version first, an `Unreleased` section at the top that collects changes until release, dates as `YYYY-MM-DD`, and these sections in each version:

| Section | For |
|---|---|
| Added | New features |
| Changed | Changes to existing behaviour |
| Deprecated | Features that still work but will be removed |
| Removed | Features removed in this version |
| Fixed | Bug fixes |
| Security | Vulnerabilities fixed |

```markdown
## [Unreleased]

## [3.0.0] - 2026-12-21

### Changed
- **Breaking:** `exportOrders()` now returns a stream instead of an array, so large exports no longer run out of memory. See [Migrating to 3.0](docs/migrate-3.0.md). (#812)

### Added
- CSV export from the Orders page, with the columns shown in the table. (#798)

### Fixed
- Order totals no longer round to the nearest cent twice for multi-currency carts. (#805)

[Unreleased]: https://github.com/acme/shop/compare/v3.0.0...HEAD
[3.0.0]: https://github.com/acme/shop/compare/v2.3.1...v3.0.0
```

Leave out sections with nothing in them. Put breaking changes first within their section, marked so they can't be missed, and repeat them in the release notes.

## Writing an entry

- **The effect, for the reader:** "CSV export from the Orders page", not "Add ExportButton component".
- **The reason, when it helps them decide:** "so large exports no longer run out of memory".
- **Names exactly as they'll type them,** in code formatting.
- **One change per entry,** with the PR or issue link.
- **Fixes describe the symptom the reader saw,** not the cause: "Totals no longer double-round", not "Fix rounding in calcTotal".
- Credit outside contributors when the project does.

## Breaking changes and migrations

A migration answers three questions: what do I change, what does it look like before and after, and how do I know it worked.

```markdown
### Migrating from 2.x to 3.0

`exportOrders()` returns a stream.

Before:
    const orders = await exportOrders(filter);
After:
    const orders = await Array.fromAsync(exportOrders(filter));

Large exports should write the stream directly instead (see the export guide). Type errors at every call site show what's left to change.
```

Short migrations live in the entry; longer ones get their own page linked from it. Deprecations name the replacement and the version that will remove them.

## Release notes

Release notes (a GitHub release, a blog post, an in-app "what's new") are the changelog's summary for a wider audience: a sentence on what the release is about, the two or three changes that matter most with a line on each, breaking changes and upgrade steps, then a link to the full changelog. Apps' user-facing notes skip anything users can't see.
