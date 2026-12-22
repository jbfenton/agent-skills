# Feature analysis

Three kinds, each answering a different question. All are co-written (`cowriting.md`). Every claim about the system cites the file, function, query or log it came from, so a reader can verify it.

## Feature walkthrough: how does it work today?

For a reader who has to change, debug or explain a feature.

**Gather by tracing, not skimming.** Start at the entry point the user touches (a route, screen, command, API endpoint, job) and follow the call path to storage and back. Record each hop as you go: file and function, what it does, what it reads and writes. Search for every other caller of the functions on the path; side entrances are where walkthroughs go wrong.

```markdown
# How <feature> works

> Checked against: git:<short commit> (<date>)
> Describes: <the files on the traced path>

The header lets `jbf-docs-sync` tell when the code has moved on.

## Summary
What the feature does for the user, and the parts involved, in one paragraph.

## Entry points
Every way in: UI, API, jobs, webhooks, admin tools.

## Flow
The main path step by step, each step naming the code (`orders/service.ts:createOrder`). A sequence diagram when more than three parts talk.

## Data
What's stored, where, its shape, and who else reads or writes it.

## Rules and edge cases
Validation, permissions, limits, retries, time zones, feature flags, and what happens when each dependency fails.

## Dependencies
Services, libraries and config it relies on, and what relies on it.

## Known issues and open questions
Things that look wrong or that the code doesn't explain.
```

Mark anything inferred rather than read ("appears to", with the reason) and anything you couldn't trace (dynamic dispatch, config loaded at runtime).

## Feature evaluation: should we build it, and how?

For a reader who has to decide.

```markdown
# <Feature>: evaluation

## Recommendation
The answer first: build, don't build, or build a smaller version, and the main reason.

## The problem
Who needs it and the evidence. If the evidence is weak, say so.

## Options
Two to four real options, including doing nothing. For each: what it is, what it costs (effort in rough sizes, with the main unknowns), what it changes in the existing system, and its risks.

## Comparison
A table of the options against the criteria the user cares about.

## What it touches
The parts of the codebase each option changes, from reading the code.

## Open questions
What would change the recommendation.
```

Rules: the criteria come from the user before the comparison is written; effort estimates state their assumptions; "do nothing" is always an option, with its cost.

## Gap or impact analysis

**Impact:** what a proposed change affects. Search the code for every use of what's changing (functions, tables, columns, endpoints, events, config keys, types), list each with its file and how it's affected, and group them: must change, must be tested, unaffected but worth knowing.

**Gap:** what's missing compared with a target (a requirement list, a standard, a competitor, a previous system). Make the target a list first, then mark each item as met, partly met or missing, with evidence for each and the size of the gap.

```markdown
# <Change or target>: impact | gap analysis

## Summary
The size of the impact or gap, and the riskiest items.

## Method
What was searched or compared, and its limits.

## Findings
| Item | Status or effect | Evidence | Effort |

## Recommendations
What to do first, and what needs a decision.
```

State the searches used, so the reader knows what wasn't covered.
