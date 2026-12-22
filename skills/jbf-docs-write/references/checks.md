# Checks

## Facts

Go through the fact list from gathering and the draft line by line:

- **Commands and code:** run each from the directory the document says, in the order it gives, and compare the output with what the document shows. Fix the document, not the reader's expectations.
- **Safety:** these are checked against `--help` or the official docs instead of run, and listed in the reply:
  - anything that acts on a shared, staging or production environment: deploys, restarts, scaling, migrations, queue and cache operations, and most runbook steps
  - anything that deletes, sends or charges
  - anything that changes the machine outside the project (global installs, `brew`, system settings), unless it runs in a container or throwaway folder, or the user agrees

  When the user names a local or staging environment that's safe to use, run them there.
- **Names and paths:** search the project for every file path, function, flag, environment variable and config key the document names (`rg -F '<name>'`). A miss is either a typo or drift.
- **Numbers and defaults:** each traced to the code, config or measurement it came from.
- **Links:** every relative link resolves to a file and heading; external links answer (`curl -sIL -o /dev/null -w '%{http_code}' <url>`), or a link checker such as `lychee` when the project uses one.
- **Versions:** match the lockfile or manifest.

## Reader test

A fresh reader with no context finds what the author can't see: missing steps, undefined terms, assumptions.

1. Write five to ten questions the intended reader would bring, and the answers the document should give. Include one task question ("What do I run to…?") and one edge case.
2. Give a fresh subagent only the document text and the questions. Ask it, for each: the answer, what was unclear or ambiguous, and what it had to assume.
3. Then ask it for contradictions, undefined terms, and anything a reader at the stated level wouldn't know.
4. Compare its answers with yours. Each wrong answer, ambiguity or assumption becomes a fix in the document.
5. Run it again after fixing, with a new subagent. Stop when it answers correctly and finds nothing new, or after two fix rounds; then list what still trips it up.

With no subagents, give the user the questions and the instruction to paste the document into a new session with them.

## Review branch

When reviewing someone's document without rewriting it, report findings as:

```
<file>:<line>  <problem>  →  <suggested fix>
```

Group them: wrong (facts, commands, links that fail), missing (what the reader needs and doesn't get), unclear (style.md and reader-test findings). Lead with the wrong ones, and end with the checks that couldn't run (commands needing credentials or production access) so the author knows what's unverified.
