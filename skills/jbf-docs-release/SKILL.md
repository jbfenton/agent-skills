---
name: jbf-docs-release
description: Writes changelogs and release notes for the people who upgrade, decides the version bump from what changed, calls out every breaking change with its migration, and follows the project's release tool and commit conventions. Use when preparing a release, writing release notes or a changelog entry, deciding a version number, setting up a changelog or release tool (Changesets, release-please, git-cliff, semantic-release), or adopting commit conventions.
---

# Releases and changelogs

A changelog is written for the **upgrader**: someone deciding whether to take a new version and what they'll have to do. Each entry says what changed for them, not what the team did. Breaking changes come first and always carry a migration.

**The project wins.** Use its changelog file and format, its version scheme, its commit conventions and its release tool. Never add a second release tool beside one that exists.

## 1. Find what's already true

Look before writing:

- the changelog file (`CHANGELOG.md`, `HISTORY.md`, per-package changelogs) and its format
- the release tool and its config: `.changeset/`, `release-please-config.json`, `cliff.toml`, `.releaserc` or a `release` key in `package.json`, a release workflow in CI
- the version scheme (semantic versioning, calendar versioning) and the current version and last tag (`git describe --tags --abbrev=0`). In a monorepo that versions packages separately, use the package's own tag pattern (`git describe --tags --abbrev=0 --match '@acme/api@*'`) and its own changelog.
- commit conventions: Conventional Commits, a commitlint config, PR title rules
- who reads the release: library users, app users, operators, an internal team

Then classify the request:

- **Release:** prepare the next version. Run every step.
- **Entry:** add a changelog entry for one change. Steps 2–3 for that change only, written where the tool expects it: a changeset file with Changesets, the commit or PR title with release-please or semantic-release, the `Unreleased` section of the changelog otherwise.
- **Set up:** a changelog, release tool or commit convention where there is none. Follow `references/tooling.md`, and ask before adding anything.

This step is done when the changelog, the tool and the last released version are listed, with their files.

## 2. Collect the changes

List everything since the last release: merged PRs (`gh pr list --state merged --limit 500 --search "merged:>=$(git log -1 --format=%cs <last-tag>)"`; the default limit of 30 silently drops the rest), commits (`git log <last-tag>..HEAD`), and any pending changeset files. For each, decide:

- **Who it affects,** and whether they'd notice.
- **Its section:** follow `references/changelog.md`.
- **Whether it's breaking,** by the rules in `references/versioning.md`. Read the diff when the commit message doesn't say; a message is a claim, not proof.

Internal changes (refactors, CI, tests, dependency bumps with no visible effect) are left out of the user-facing notes, or grouped in one line. A dependency bump that fixes a vulnerability goes under Security.

## 3. Write

- Entries per `references/changelog.md`: what changed for the reader, in their words, with a link to the PR or issue.
- Every breaking change has a migration: what to change, before and after, and how to tell it worked.
- Release notes, when the project publishes them, lead with the two or three changes that matter most, then link to the full changelog.
- The version bump follows from the entries (`references/versioning.md`). State the reason in the reply.

## 4. Check

- Every merged PR from step 2 is in an entry or deliberately left out, and the reply lists the ones left out.
- Every breaking change is in the breaking section with a migration, and the version bump matches.
- Links resolve, versions and dates are right, and the file still renders in the project's format.
- With a release tool, run its dry run or preview (`references/tooling.md`) and compare its output with the entries.

Ask the user before tagging, publishing, creating a GitHub release, or merging a release PR: each one is visible to everyone who watches the project.

## Done

The final reply is the evidence. It contains:

- the branch (Release, Entry or Set up), the tool, and the last released version
- the entries written, and the changes left out with why
- the version bump and the change that decided it
- every breaking change with its migration
- the dry run result, and what is waiting for the user's go-ahead

A release with an unexplained breaking change or no version reason isn't finished.
