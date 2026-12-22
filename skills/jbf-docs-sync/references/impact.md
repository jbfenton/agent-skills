# From a change to its search terms

## Read the change

```bash
fork=$(git merge-base <base> HEAD)      # where the branch left <base>
git diff --stat "$fork"                  # files touched, committed and not
git diff "$fork"                         # the change itself, including uncommitted edits
git status --short                       # new files, which git diff doesn't show until added
git log --oneline <base>..HEAD           # intent, from commit messages
```

`<base>` is the branch the change merges into (`main`), or the last release tag for an audit since a release.

## List the search terms

Go through the diff file by file and write down every term a doc might mention:

| Change in the diff | Search for |
|---|---|
| Renamed or removed function, class, component, type | the old name |
| Renamed or moved file or folder | the old path, and its basename |
| CLI flag, subcommand, script name added, renamed or removed | the old and new names (`--dry-run`, `npm run seed`) |
| Environment variable or config key | the key name (`DATABASE_URL`, `retry.maxAttempts`) |
| Default value changed | the key name and the old value |
| HTTP route, event name, queue, table or column | the name and the path |
| Error message or log line changed | a distinctive phrase from the old text |
| Version requirement (runtime, dependency) | the old version number |
| Behaviour changed with no rename (limits, ordering, retries, permissions) | the concept in words the docs would use ("retries", "rate limit") |

Behaviour changes are the ones searches miss; read the docs sections about that feature even when no term matches.

## Search

```bash
# every doc location from step 1; -F for literal names, -i for concepts
rg -n -F 'oldName' README.md docs/ CONTRIBUTING.md
rg -n -i 'rate limit' docs/
```

Include code: doc comments, help strings and examples live there too (`rg -n -F 'oldName' --type-add 'doc:*.{md,mdx,rst,txt}' -t doc -t ts`).

For each hit, record: term, file:line, and whether it needs an update or is still correct (for example, a changelog entry about the old name).

## Audit without a diff

Read each doc and list the checkable facts it states: commands, paths, names, defaults, versions, behaviours. Verify each against the code (search, read the code path, or run it), and mark it current, drifted or unverifiable. Start with the README and the most visited pages.
