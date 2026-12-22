# Release tools

Detect the tool from its files, and follow it. Check the installed version's docs before changing its config; these notes were checked in December 2026.

| Tool | Files | How it works | Preview |
|---|---|---|---|
| **Changesets** (`@changesets/cli`, v3) | `.changeset/config.json`, `.changeset/*.md` | Each PR adds a changeset file naming the packages, the bump and a summary (`npx @changesets/cli`, or the `changeset` binary once installed). `changeset version` applies them to versions and changelogs; `changeset publish` publishes. In CI, `changesets/action` keeps a versioning PR open. | `changeset status` |
| **release-please** | `release-please-config.json`, `.release-please-manifest.json`, a workflow using `googleapis/release-please-action@v4` | Reads Conventional Commits on the main branch and keeps a release PR open with the version bump and changelog; merging it tags and creates the GitHub release. It doesn't publish to package registries; a later workflow step does. | The open release PR |
| **git-cliff** | `cliff.toml` | Generates a changelog from Git history and a template. `git cliff --init` creates the config; `git cliff -o CHANGELOG.md` writes it; `--unreleased` and `--prepend` add only new entries; `--bumped-version` prints the next version. | `git cliff --unreleased` to stdout |
| **semantic-release** (v26) | `.releaserc` (or `.yaml`, `.json`, `.js`), `release.config.js`, or `release` in `package.json` | Fully automated in CI: reads Conventional Commits, picks the version, writes notes, tags and publishes, with no human step. Docs at semantic-release.org. | `npx semantic-release --dry-run` (outside CI it still needs a `GITHUB_TOKEN` or `GH_TOKEN` to read the repository) |

Generated changelogs are only as good as the commit messages. Where a tool writes the changelog, review its draft against the rules in `changelog.md` and fix entries through the tool's own mechanism (the changeset text, the PR title, a commit override) rather than by hand-editing generated output that the next run will overwrite.

## Choosing one

Ask the user before adding a tool. With nothing in place:

- **JavaScript or TypeScript monorepo, or a published package:** Changesets. Contributors write the user-facing summary in each PR, which gives the best entries.
- **Any language, GitHub, Conventional Commits already in use:** release-please. A human approves each release by merging its PR.
- **A changelog file from history without changing the release process:** git-cliff.
- **Fully automatic publishing on every merge:** semantic-release, only when the team wants no human step.
- **A small project with few releases:** a hand-written `CHANGELOG.md` in the Keep a Changelog format and no tool.

## Commit conventions

When adopting Conventional Commits, enforce them where messages are written: commitlint in a commit hook or CI, or a PR title check when the project squash-merges. Agree the list of scopes with the user.

## Publishing

Tagging, publishing to a registry, creating a GitHub release and merging a release PR are visible to everyone and hard to undo. Run the preview, show the result, and wait for the user's go-ahead for each.
