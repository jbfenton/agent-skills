# Drift checks

Run the project's own docs checks first (`package.json` scripts, `Makefile`, CI). The checks below are what to run, and to propose for CI, when it has none.

## Links

- **Relative links and anchors:** every `[text](path#heading)` resolves to a file and heading. `lychee --offline --include-fragments .` checks local links and their anchors without the network; `markdown-link-check` is an alternative in Node projects.
- **External links:** `lychee .` (network). Run it on a schedule rather than on every PR, so a third-party outage doesn't block merges.
- Docs sites usually have their own broken-link setting (Docusaurus `onBrokenLinks`, for example); make sure it fails the build.

## Examples

Code blocks that no build runs rot first.

- **Typed languages:** extract the blocks and type-check them, or move them into example files that are compiled or tested and included in the docs.
- **Shell commands:** run the quick start in CI in a clean container.
- **Doc comments:** doctest-style runners where the language has one (Rust doc tests, Python `doctest`).

Start with the README's quick start; it's the example most readers run.

## Old names

After a rename, a search for the old name in docs should return only historical documents:

```bash
rg -n -F 'oldName' README.md docs/ || echo "no mentions"
```

## Fingerprints

For docs that describe specific code (a feature walkthrough, a runbook, a design doc for a built system), record what the doc was checked against, at the top:

```markdown
> Checked against: git:9c4e1d2 (2026-12-21)
> Describes: src/orders/service.ts, src/orders/export.ts, config/orders.yaml
```

Then staleness is one command, with no rereading:

```bash
git diff --stat 9c4e1d2..HEAD -- src/orders/service.ts src/orders/export.ts config/orders.yaml
```

Empty output: the code hasn't changed since the doc was checked. Any output: reread those files, update the doc, and stamp the new commit and date. To check every such doc:

1. Find them: `rg -l '^> Describes: ' --glob '*.md' --glob '*.mdx'`.
2. For each, read the commit and the paths from its header, and run `git diff --name-only <commit> -- <paths>` (this includes uncommitted edits). A commit git doesn't know, or a `Describes:` line with no paths, is a finding too.
3. List the stale docs with the files that changed.

If the user wants this in CI or on a schedule, write the check in the project's own scripting language with them, and make it block merges only if they agree.

## CI

Propose a docs job with, in order of value: local link check, the quick start run, example type-checks, then fingerprint staleness as a report. Add it only after the user agrees.
