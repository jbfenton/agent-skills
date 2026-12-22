---
name: jbf-docs-write
description: Writes, revises and reviews documents for people (READMEs, guides, system design docs, product requirements, runbooks, feature analyses, decision records) by settling the reader and their task first, gathering every fact from the user and the code before drafting, checking each command and claim against the project, and testing the draft on a reader with no context. Use when asked to write, document, explain or analyse something in a doc, to draft a design doc, PRD, runbook or README, to explain how a feature works, to evaluate a proposed feature, or to review or improve an existing document.
---

# Writing documents

A document is for a **reader** with a **task**: after reading, they can install the thing, run the procedure, approve the design, build the feature, or decide. Settle the reader and the task first; every section either serves that task or goes.

**The project wins.** Use its templates, style guide, docs folder, heading conventions and decision record format. This skill's type shapes and `references/style.md` apply only where the project has nothing.

## 1. Find what's already true

Look before writing:

- the docs that already exist, where they live, and any template for this type
- a style guide or writing conventions (`CONTRIBUTING.md`, a docs `README`, a linter such as Vale)
- the decision record folder and format, if the project has one
- what the user said about the reader: who they are, what they already know, what they'll do next
- where the document will live: the project's docs folder and naming; with none, propose a path and confirm it. An analysis the user only wants answered can stay in the reply.

Then classify the request:

- **Write:** a new document. Run every step.
- **Revise:** improve an existing one. Read it fully, list what fails against steps 2–5, then fix those.
- **Review:** report on a document without rewriting it. Run step 5's checks and `references/style.md` against it, and report each finding with its line and a suggested fix.

This step is done when the reader, their task, the document type and its path are written down. Pick the type from the table:

| Reader's task | Type | Reference |
|---|---|---|
| Start using or contributing to a project | README | `references/types.md` |
| Do one job (set up, migrate, configure) | Guide | `references/types.md` |
| Respond to an alert or run an operation under pressure | Runbook | `references/types.md` |
| Know why a past choice was made | Decision record | `references/types.md` |
| Approve or build a system design | System design doc | `references/design.md` |
| Agree what a product or feature must do | Product requirements (PRD) | `references/design.md` |
| Understand how an existing feature works | Feature walkthrough | `references/analysis.md` |
| Decide whether and how to build a feature | Feature evaluation | `references/analysis.md` |
| See what a change affects, or what's missing | Gap or impact analysis | `references/analysis.md` |

A request that mixes tasks becomes separate documents that link to each other.

## 2. Gather

Follow `references/gather.md`: ask the user the questions for the type, and read the code, config and history for every fact the document will state. Write down where each fact came from.

This step is done when every question is answered, or recorded as an open question the document will state.

## 3. Outline

Write the headings, with one line each on what the section tells the reader. Design docs, PRDs and analyses are **co-written**: agree the outline with the user, then follow the loop in `references/cowriting.md`. Short documents go straight to a full draft.

## 4. Draft

Write in the project's style, or `references/style.md` when it has none. Facts come from step 2's sources; anything not yet known is written as an open question, never filled with a guess.

## 5. Check

Follow `references/checks.md`:

- run every command and code example, or mark the ones that can't run here and why
- confirm every path, name, flag, config key, link and number against the project
- give a fresh subagent only the document and the reader's questions, and fix what it gets wrong or finds unclear

Commands that act on a shared or production environment, or change the machine outside the project, follow the safety rules in `references/checks.md`: checked rather than run unless the user names a safe place to run them. If no subagent is available, give the user the reader questions to try in a new session.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (Write, Revise or Review), the reader, their task and the document type
- the document's path, or the findings for a Review
- the facts checked and how: commands run with their results, paths and links confirmed, and the checks that couldn't run and why
- the reader test: the questions asked, what the fresh reader got wrong, and what changed
- the open questions left in the document

A document whose commands weren't run and that no fresh reader tested isn't finished.
