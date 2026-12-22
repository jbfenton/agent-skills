# Design: documentation skills

Status: built in `skills/jbf-docs-write/`, `skills/jbf-docs-sync/` and `skills/jbf-docs-release/` (2026-12-21). Release tool facts checked against their official docs that day: Keep a Changelog 1.1.0, Conventional Commits 1.0.0, SemVer 2.0.0, Changesets 3, release-please-action v4, git-cliff, semantic-release 26.

This covers the documents engineers write around code: READMEs, guides and how-tos, system design docs, product requirements (PRDs), runbooks, feature analyses, decision records, changelogs and release notes, and keeping all of them true as the code changes. It proposes **three skills**, `jbf-docs-write`, `jbf-docs-sync` and `jbf-docs-release`, in a new `jbf-docs-` area.

## The jobs

### `jbf-docs-write`: a document that works for its reader

When an agent writes or revises a document, it settles who reads it and what they need to do afterwards, picks the document type that fits that need, gathers the facts from the user and the code before drafting, checks every command, path and example against the project, and tests the draft on a reader with no context.

It prevents these failures:

- **Wrong type:** a tutorial, a reference and a design rationale mixed in one page, so no reader gets what they came for.
- **Drafting from the gap:** the agent writes before it knows what the user knows, filling holes with plausible guesses.
- **Untested instructions:** install steps, commands and code examples that were never run and don't work.
- **Writer's context:** terms, acronyms and background the author knows and the reader doesn't.
- **Filler:** generic intros, restated headings, marketing tone, sentences that carry nothing.
- **Unchecked drafts:** a document nobody read cold before it shipped.

### `jbf-docs-sync`: docs that stay true

When code changes, or when asked whether the docs are current, the agent finds every document the change affects, updates them in the same change, and sets up cheap checks so drift is caught by a script rather than a reader.

It prevents these failures:

- **Silent drift:** a renamed flag, moved file or changed default that the README still describes.
- **Duplicated facts:** the same fact written in four places, three of which go stale.
- **Unverifiable claims:** numbers and behaviours with no source a reader can check.
- **Dead links and examples** that no build ever runs.

### `jbf-docs-release`: changelogs and release notes

When an agent prepares a release, sets up a changelog, or writes release notes, it follows the project's versioning and commit conventions, writes entries for the people who upgrade (what changed for them, what they must do), and calls out breaking changes with migration steps.

It prevents these failures:

- **Commit logs as changelogs:** "fix typo", "wip" and internal refactors listed for users.
- **Hidden breaking changes:** a breaking change in a minor version, or with no migration steps.
- **Tooling sprawl:** a second release tool added beside the one the project already uses.

## Where they sit

| Concern | Owner |
|---|---|
| Documents agents read: `AGENTS.md`, `CLAUDE.md`, skills | `writing-for-agents` (installed, not ours) |
| A library's documentation site: quick starts, Learn, Guides, Reference | `perfect-docs` (installed, not ours) |
| Glossaries and the domain model | `domain-modeling` (installed, not ours) |
| **Writing and reviewing a document for people, including decision records** | **`jbf-docs-write`** |
| **Keeping docs true to the code** | **`jbf-docs-sync`** |
| **Changelogs, release notes, version and commit conventions** | **`jbf-docs-release`** |
| API reference generated from OpenAPI | Backend: APIs group |
| Release pipelines in CI | Infrastructure: CI/CD group |

## Proposed shape

```
skills/jbf-docs-write/
├── SKILL.md
└── references/
    ├── types.md       # README, guide, runbook, decision record: the shape of each, and the reader-need test that picks one
    ├── design.md      # system design docs and PRDs: sections, co-writing section by section
    ├── analysis.md    # feature analysis: how an existing feature works, evaluating a proposal, gap and impact analysis
    ├── gather.md      # questions before drafting, reading the code for facts, what to ask the user for
    ├── style.md       # plain, direct prose: front-loading, one term per idea, lists and tables, examples, headings that say something
    └── checks.md      # run every command and example, check paths and links, reader test with a fresh agent, the review branch
skills/jbf-docs-sync/
├── SKILL.md
└── references/
    ├── impact.md      # from a diff to the docs it affects: names, flags, paths, config keys, defaults, behaviours
    ├── sources.md     # one home per fact, links instead of copies, citing sources for numbers
    └── checks.md      # link checking, running code blocks, fingerprints of the code a doc describes, CI wiring
skills/jbf-docs-release/
├── SKILL.md
└── references/
    ├── changelog.md   # Keep a Changelog sections, Unreleased, writing an entry for the reader, breaking changes and migrations
    ├── versioning.md  # semantic versioning, Conventional Commits, when a change is breaking
    └── tooling.md     # the common tools (Changesets, release-please, git-cliff, semantic-release) and how to detect and follow the one in use
```

### `jbf-docs-write` steps

1. **Find what's already true.** Existing docs and their layout, templates, a style guide, the decision record format if any, and the audience the user names.
2. **Classify:** Write (a new document), Revise (an existing one), or Review (report on one without rewriting). Pick the document type from `types.md`.
3. **Gather.** Ask the questions `gather.md` lists for the type; read the code for every fact the document states. Done when the open questions are answered or listed in the draft as open.
4. **Outline**, and show it to the user for longer documents before drafting.
5. **Draft** in the project's style, or `style.md` when it has none.
6. **Check:** run every command and code example, confirm every path, flag and link exists, then give the draft to a fresh agent with only the document and the reader's questions, and fix what it gets wrong.

**Done** when the reply lists the type and audience, the facts checked and how, and the reader test's questions and results.

### `jbf-docs-sync` steps

1. **Find the docs:** every Markdown file, docs site, code comment block and help text that describes behaviour.
2. **Map the change** (a diff, a branch, or "are the docs current?") to the names, paths, flags, defaults and behaviours it touches, and search the docs for each.
3. **Update** each affected passage in the same change; move duplicated facts to one home and link to it.
4. **Prove** it with the checks in `checks.md`, and offer to add them to CI where none exist.

**Done** when the reply lists every search term, every doc touched or confirmed current, and the check results.

### `jbf-docs-release` steps

1. **Find what's already true:** the changelog file and its format, the version scheme, commit conventions, and the release tool.
2. **Collect** the changes since the last release from merged PRs and commits, and group them for the reader.
3. **Write** the entries and the release notes; decide the version bump from the breaking changes.
4. **Check** with the user before tagging, publishing or running a release tool.

**Done** when the reply shows the entries, the version bump and its reason, and every breaking change with its migration.

## Out of scope

- Documents for agents (`writing-for-agents`) and library documentation sites (`perfect-docs`).
- Marketing copy, blog posts and long-form articles.
- Word, PDF and slide formats.
- Generated API reference (APIs group) and release pipelines (CI/CD group).

## Decisions

Taken on 2026-12-21.

1. **What to cover.** The user writes READMEs, guides, system design docs, product requirements (PRDs), runbooks and feature analysis (how an existing feature works, evaluating a proposed feature, and gap or impact analysis). All are document types in `jbf-docs-write`; design docs and PRDs share `design.md`, and the three analyses get `analysis.md`. User-facing help centres and library documentation sites are out.
2. **How to split.** Three skills, kept even though changelogs and decision records weren't on the user's list: they're reached at different moments (writing, after a code change, at release time) and checked differently.
3. **Names and area.** A new `jbf-docs-` area, since documentation spans frontend, backend and infrastructure.
4. **Decision records.** A document type inside `jbf-docs-write` that follows the project's existing format; with none, a short record (context, decision, consequences) numbered in `docs/adr/`, with superseded records marked and linked rather than deleted.
5. **Co-writing depth.** Long documents (design docs, PRDs, analyses) are drafted section by section with the user after an agreed outline; short ones in one pass.
6. **Reader test.** A fresh subagent gets only the document and a reader's questions, and its wrong answers become fixes; with no subagents, the agent gives the user the questions to run in a new session.
7. **Style.** Our own short style reference, used only when the project has no style guide.
8. **Grounding and drift checks.** Link checks and running code examples in CI, plus optional fingerprint headers (the commit and code paths a doc describes, checked with `git diff`).
9. **Release tooling.** Follow the project's tool; with none, recommend Changesets for JavaScript monorepos and release-please or git-cliff otherwise, and ask before adding one.
