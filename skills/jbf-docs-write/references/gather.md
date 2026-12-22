# Gathering

Drafting starts when you know what the user knows. Close that gap first.

## Ask the user

Start with these, then the type's own questions. Ask them together, numbered, and say short answers are fine.

- Who reads this, and what do they already know?
- What should they be able to do, or decide, after reading?
- Is there a template, an example to match, or a place it must live?
- What's the deadline or the review it's for?

Then invite a dump: notes, threads, tickets, earlier docs, links. If a connector or tool can read a linked source, say you'll read it, then read it. Ask before searching connected tools for things the user didn't point to.

| Type | Also ask |
|---|---|
| README | Who installs it, on what platforms; the one thing people use it for most |
| Guide | The starting state, the finished state, what usually goes wrong |
| Runbook | The exact alert or symptom, who's on call, what access they have, what has gone wrong before |
| Decision record | The options that were on the table, who decided, what forced the decision |
| Design doc | Constraints (scale, deadlines, team, budget), what was already ruled out and why, who must approve |
| PRD | The evidence for the problem, the metric that would show success, what's out of scope |
| Walkthrough | The entry point, what the reader will do with it (change, debug, hand over) |
| Evaluation | The criteria for deciding, the options already considered, constraints on effort |
| Gap or impact | The target or the change, exactly |

After the dump, ask a second round of five to ten numbered questions about the gaps you can now see.

## Read the project

Every fact the document states is read, not remembered:

- commands from `package.json` scripts, `Makefile`, CI config and `--help` output
- names, paths, flags, environment variables and defaults from the code and config
- versions from lockfiles and manifests
- behaviour from the code path, the tests and, where safe, by running it
- history from `git log` and linked PRs, when the document explains why

Keep a list of each fact and its source as you go; step 5's checks run against it.

## Done

Gathering is done when you could answer a sceptical reader's "how do you know?" for every fact, and every remaining unknown is written down as an open question.
