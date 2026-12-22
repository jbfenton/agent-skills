# One home per fact

A fact written in four places goes stale in three. Give each fact one **home** and link to it.

## Choosing the home

| Fact | Home |
|---|---|
| Commands to build, test, run | The project's scripts (`package.json`, `Makefile`); docs show the script name, not the command it wraps |
| Config options and defaults | The config schema or one reference table; other pages link to it |
| API behaviour | The doc comment or generated reference |
| Why a choice was made | A decision record |
| How to do a task | One guide; the README links to it |
| Versions and requirements | The manifest (`engines`, `.nvmrc`, `requires-python`); docs state it once |

When the code can be the home (a schema, a `--help` output, a generated table), prefer it: it can't drift from itself. Docs then link to it or are generated from it.

## Consolidating

1. Find every copy of the fact (`rg -n -F`).
2. Pick the home by the table above, and make sure it's complete there.
3. Replace each other copy with a link and, at most, a one-line summary.

## Citing sources

When a doc states a number, limit or measurement (latency, a quota, a benchmark), give its source next to it: the file and line, the dashboard, the query, or the date it was measured. A reader can then check it, and the next sync knows where to look.
