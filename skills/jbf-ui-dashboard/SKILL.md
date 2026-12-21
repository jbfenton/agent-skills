---
name: jbf-ui-dashboard
description: Builds and reworks dashboards (metrics, monitoring, admin overviews, analytics pages) by defining every metric before drawing it, laying the screen out from summary to detail, choosing each chart for the question it answers, and checking the numbers and the render. Use when building a dashboard or report page, adding a KPI, stat card or chart to one, or when a dashboard is cluttered, misleading, slow or disagrees with another screen.
---

# Dashboards

A dashboard exists to support **decisions**. Every number on it answers a question someone acts on, has one written definition, and is shown with the context that says whether it is good or bad. Define the metrics first, then lay them out, then draw them, then prove the numbers are right.

**The project wins.** The look comes from `jbf-ui-direction` (Operate mode). Use the project's charting library, chart tokens, layout primitives and data layer. With no charting library, ask before adding one; for React, suggest Recharts or the design system's own charts.

## 1. Find what's already true

Look before building:

- the charting library and any chart wrappers the project already has
- chart color tokens (categorical, sequential, status) in `DESIGN.md` or the token file; a missing set is designed with `references/charts.md` and added as tokens through the `jbf-ui-tokens` skill
- existing metric definitions: a metrics layer, a semantic model, SQL views, shared query functions, or a glossary
- where the data comes from, how fresh it is, and the time zone it is stored in
- other screens that already show the same numbers

Then classify the request:

- **Build:** a new dashboard. Run every step.
- **Add:** a metric or chart on an existing dashboard. Write its metric card (step 2), place it within the existing hierarchy (step 3), then steps 4 and 5.
- **Rework:** a dashboard that is cluttered, misleading or slow. Audit it against step 5 first and list the failures, then fix through steps 2–4.

This step is done when the library, the chart tokens, the data sources, the existing metric definitions and the other screens showing the same numbers are listed, with their files.

## 2. Define the metrics

Ask the user who uses the dashboard and which decisions it supports. Then write a **metric card** for every number, following `references/metrics.md`: the question, the definition, the formula, the grain, the source, the comparison, the target, the freshness and the time zone.

Show the cards to the user and get them confirmed before drawing anything. A headline number the user can't tie to a decision is cut. Business formulas (MRR, churn, conversion) come from the user or the project, never from a guess.

## 3. Lay it out

Follow `references/layout.md`: the few headline numbers first, trends next, detail and tables last; filters and the time range in the URL; a drill-down path from every headline to the rows behind it. Reflow follows the `jbf-ui-layout` skill.

## 4. Build the charts

Pick each chart for its question and follow the encoding rules in `references/charts.md`. Every chart and stat card handles loading, empty, partial and error states, and shows when its data was last updated. Fetching and refresh follow the `jbf-ui-data` skill.

## 5. Check

Follow `references/checks.md`:

- reconcile each headline number against its source with a direct query, and against any other screen that shows it
- render every state: loading, empty, partial period, error and stale
- capture the dashboard at 1440px and 390px, in each theme the project has, into `.design-review/dashboard/`
- time the refresh, and look at the queries it runs

If the sources can't be queried (no access, or no go-ahead for production data), stop and tell the user the numbers can't be reconciled yet; ask for access to a replica or seeded data, or to finish unreconciled.

If no browser tool is available, stop and tell the user the dashboard can't be checked yet. Ask whether to enable a browser tool or finish unverified. Tell the user to add `.design-review/` to `.gitignore`.

Fix what fails and check again. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch (Build, Add or Rework) and what step 1 found
- the confirmed metric cards
- the layout, top to bottom, and the chart chosen for each metric with the question it answers
- the reconciliation result for each headline number
- the state renders, the capture paths, and the refresh timing with any expensive query flagged

A dashboard whose numbers haven't been reconciled isn't finished.
