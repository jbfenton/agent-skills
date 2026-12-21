# Design: `jbf-ui-dashboard` skill

Status: built in `skills/jbf-ui-dashboard/` (2026-12-21), with the recommendations below; the user asked to finish the group directly.

## The job

When an agent builds or reworks a dashboard (metrics, monitoring, admin overview, analytics page), it starts from the decisions the dashboard supports, defines every metric before drawing it, lays the screen out from summary to detail, picks each chart for the question it answers, and checks the numbers and the render.

It prevents these failures:

- **Metric soup:** every available number on screen, none tied to a decision.
- **Undefined numbers:** "Active users" or "MRR" with no formula, period or source, so two screens disagree.
- **Context-free figures:** a number with no comparison, target or trend, so nobody can tell good from bad.
- **Wrong charts:** pies with many slices, dual axes, 3D, truncated bar axes, color as the only signal.
- **Broken states:** charts that render nothing for empty or partial periods, stale data shown as current, time zone shifts.
- **Expensive live views:** heavy queries re-run on every refresh against the production database.

## Where it sits

| Concern | Owner |
|---|---|
| The look and the Operate mode | `jbf-ui-direction` |
| Chart colors as tokens (categorical, sequential, status) | `jbf-ui-tokens` |
| Fetching, caching, refresh | `jbf-ui-data` |
| Grid reflow | `jbf-ui-layout` |
| Chart accessibility | `jbf-ui-audit` |
| Metric definitions, layout hierarchy, chart choice, dashboard states | **`jbf-ui-dashboard`** |
| Pipelines, warehouses and pre-aggregation jobs | Backend groups |

## Shape

```
skills/jbf-ui-dashboard/
├── SKILL.md
└── references/
    ├── metrics.md   # the metric card: question, definition, formula, grain, source, comparison, target, freshness
    ├── layout.md    # summary to detail, density per audience, filters and time range, drill-down
    ├── charts.md    # chart by question, encoding rules, color, numbers and units, chart accessibility
    └── checks.md    # number reconciliation, states, captures, performance of refresh
```

## Decisions (taken as recommended)

1. **One skill**, `jbf-ui-dashboard`, in the frontend area. The alternative was folding it into `jbf-ui-direction`.
2. **Metric definitions before layout**: every number gets a written definition the user confirms. The alternative was to design from available data.
3. **Charting library:** follow the project's; with none, ask before adding one, suggesting Recharts or the project's design-system charts for React.
4. **Business KPI catalogues** (SaaS, sales, marketing formulas) are left out: they belong to the business, and the skill asks for the definitions instead.
5. **Data pipelines out of scope**: the skill flags expensive queries and recommends pre-aggregation, but building it belongs to the backend groups.
