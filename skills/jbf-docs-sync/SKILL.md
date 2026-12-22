---
name: jbf-docs-sync
description: Keeps documentation true to the code by mapping a change to every name, path, flag, default and behaviour it touches, finding and updating each doc that mentions them in the same change, giving each fact one home, and adding checks that catch drift automatically. Use after changing code that docs describe, before merging a branch, when asked whether the docs are current or to audit them for drift, or when setting up link, example or staleness checks for docs.
---

# Keeping docs in sync

Docs **drift** when code changes and the text describing it doesn't. Treat every change as a search: list what changed, find every place the docs mention it, update those passages in the same change, and leave a check behind so the next drift is caught by a script.

**The project wins.** Use its docs locations, docs tooling, link checker and CI. Writing new documents belongs to `jbf-docs-write`; this skill updates and checks existing ones.

## 1. Find the docs

List every place behaviour is described, with its path:

- Markdown and other doc files: `README*`, `docs/`, `CONTRIBUTING.md`, design docs, runbooks, decision records, changelogs
- a docs site's source folder and its config
- help text, CLI `--help` output, error messages that tell the user what to do
- doc comments on public APIs, and generated reference
- examples and sample projects
- `AGENTS.md`, `CLAUDE.md` and skills, which agents follow as instructions

Then classify the request:

- **Change:** a diff, branch or PR. Run every step for what it touches.
- **Audit:** "are the docs current?". Run step 2 over the docs instead of a diff: list each fact the docs state about code, and verify it.
- **Set up checks:** go to step 4.

This step is done when the doc locations are listed.

## 2. Map the change

Follow `references/impact.md`: from the diff, list every **search term** the change touches (renamed or removed names, paths, flags, environment variables, config keys, defaults, endpoints, commands, error messages, versions, behaviours), and search every doc location for each. Record each hit with its file and line.

This step is done when every term has been searched and every hit is listed as needs update or still correct.

## 3. Update

- Change each passage that needs it, in the same branch as the code.
- When one fact is written in several places, keep it in one **home** and link to it from the others, following `references/sources.md`.
- Doc comments and help text change with the code they describe.
- Historical documents (changelog entries for past releases, accepted decision records, dated analyses) aren't rewritten; add a note or a new record if they now mislead.
- Agent instructions (`AGENTS.md`, skills) follow the `writing-for-agents` skill when it's installed.
- A change users will notice also gets a changelog entry: the Entry branch of `jbf-docs-release`.

## 4. Check

Follow `references/checks.md`: run the project's link and example checks, or the commands given there when it has none, and re-run step 2's searches for the old names to confirm nothing still mentions them.

Where the project has no automated docs checks, propose them for CI and add them only when the user agrees.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (Change, Audit or Set up checks) and the doc locations from step 1
- every search term and its hits, each marked updated or still correct
- the facts moved to a single home, and the historical documents left alone
- the check results, including the re-run searches for old names
- any checks proposed or added to CI

A change whose search terms weren't all searched isn't finished.
