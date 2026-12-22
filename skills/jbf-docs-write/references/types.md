# Document types

Each shape below is the default when the project has no template. Drop a section that has nothing to say rather than filling it.

## README

The front door. A reader decides in a minute whether the project is for them, then gets it running.

1. **Name and one sentence:** what it is and who it's for.
2. **What it does:** three to five lines, or a short list of capabilities. A screenshot or example output when it shows more than words.
3. **Quick start:** the shortest path from nothing to a working result, as commands the reader copies. State prerequisites with versions first.
4. **Usage:** the common tasks, each with an example.
5. **Configuration:** a table of options, environment variables or flags: name, default, meaning.
6. **Development:** how to install dependencies, run, test and lint, if contributors read this file.
7. **Links:** fuller docs, the changelog, how to get help, the licence.

Keep the README short and link out. A section that grows past a screen becomes its own guide.

## Guide

One task, start to finish, for a reader who knows what they want to do.

- **Title** names the task as the reader would search for it: "Rotate the database password", not "Credentials".
- **Before you start:** prerequisites, access needed, time it takes, and anything that can't be undone.
- **Steps:** numbered, one action each, with the exact command or click and what the reader should see afterwards.
- **Check it worked:** how the reader confirms success.
- **If something goes wrong:** the common failures, each with its symptom and fix.
- **Next:** where to go from here.

A guide teaches only what the task needs; background lives in an explanation or design doc and is linked.

## Runbook

A procedure for someone under pressure, often at night, often not the author.

- **When to use:** the alert name or symptom that brings the reader here, quoted exactly as they'll see it.
- **Impact:** who or what is affected and how urgent it is.
- **Check first:** the dashboards, logs and commands that confirm the diagnosis, each with what a bad result looks like.
- **Fix:** numbered steps with copyable commands, the expected output of each, and a decision point where paths branch ("If the queue is above 10,000, go to step 6").
- **Roll back:** how to undo each risky step.
- **Escalate:** who to call, when, and what to tell them.
- **Afterwards:** what to record and who to tell.

Rules: every command is complete (no "set the right region"), destructive steps say so before the command, and nothing depends on reading another page first.

## Decision record

Why a choice was made, for a reader who arrives later wondering whether it still holds.

Follow the project's format and numbering. With none, number records in `docs/adr/` (`0007-use-postgres-for-events.md`) and use:

```markdown
# 7. Use Postgres for the event store

Status: Accepted (2026-12-21)

## Context
The forces at play: the problem, constraints, and what made a decision necessary now.

## Decision
What we chose, in one or two sentences.

## Consequences
What becomes easier, what becomes harder, and what we'll watch for.

## Options considered
Only when a rejected option is likely to be proposed again: what it was and why not.
```

- A record can be a few paragraphs. It records that a decision was made and why, not a full design.
- Write one when a choice is hard to reverse, surprising, or likely to be questioned; not for routine choices.
- Accepted records aren't rewritten. A changed decision gets a new record; the old one's status becomes `Superseded by 12`, with a link both ways.
- Keep an index (`docs/adr/README.md`) of number, title and status when the project has more than a handful.
