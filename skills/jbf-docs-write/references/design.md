# System design docs and product requirements

Both exist to reach agreement before building: a PRD on **what** and **why**, a design doc on **how**. Keep them apart; a design doc links to its PRD instead of restating it. Both are co-written (`cowriting.md`).

## Product requirements (PRD)

```markdown
# <Feature or product>: requirements

Status: Draft | In review | Agreed · Owner · Last updated

## Summary
Three or four sentences: the problem, who has it, what we'll build, how we'll know it worked.

## Problem
Who has it, how they deal with it today, and the evidence (data, support tickets, research).

## Goals and non-goals
What this must achieve, and what it deliberately won't.

## Users and scenarios
The people affected and the situations they're in, as short narratives or jobs.

## Requirements
Numbered, each testable, with a priority (must, should, could):
R1 (must): A customer can export their order history as CSV from the Orders page.

## Success measures
The metrics, their current value, the target, and when they'll be measured.

## Scope and phasing
What ships first, what follows.

## Risks and open questions
Each with an owner.
```

Rules: requirements describe behaviour the user sees, not implementation; every requirement can be checked by someone who didn't write it; each success measure has a baseline.

## System design doc

```markdown
# <System or change>: design

Status · Authors · Reviewers · Last updated · Links: PRD, tickets

## Summary
The problem and the proposed design in one paragraph, for a reader who stops here.

## Context
What exists today (with a diagram), what's wrong with it or missing, and the constraints.

## Goals and non-goals

## Proposal
The design: components and their responsibilities, data model, interfaces and APIs, the main flows step by step, and a diagram for each that needs one.

## Alternatives considered
Each serious option, why it lost. The reader should see the choice was made, not defaulted.

## Cross-cutting concerns
Only those that apply: security and privacy, performance and scale (with numbers), reliability and failure modes, observability, cost, migration and rollout, backwards compatibility.

## Risks and open questions

## Plan
Milestones, and how the work splits.
```

Rules: state numbers (requests per second, data size, latency budget) rather than "scalable" or "fast"; every component in a diagram is named the same in the text; describe failure behaviour, not only the happy path; decisions that outlive the document become decision records (`types.md`).

Diagrams: use what the project renders (Mermaid in Markdown on GitHub and most docs tools). One idea per diagram, labelled arrows, and the same names as the text.
