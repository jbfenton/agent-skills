# Dashboard layout

## Summary to detail

Read top to bottom, the screen narrows from "how are we doing" to "why":

1. **Headline row:** four to six stat cards. Each shows the value, its unit, the change against its comparison, and a direction that says whether the change is good (green for up is wrong for error rate).
2. **Trends:** the headlines over time, at the grain on their cards.
3. **Breakdowns:** the same metrics split by the dimensions people act on (region, plan, channel).
4. **Detail:** a table of the rows behind the numbers, sortable and exportable if the project allows.

Each level answers the question the level above raises. If a chart answers no question raised above it, it belongs on another view.

## Density by audience

| Audience | Shape |
|---|---|
| Leadership | Few headlines, long time ranges, little interaction. Fits one screen at 1440px. |
| Team or operations | More metrics, shorter ranges, filters, drill-down. Scrolling is fine; the headline row stays at the top. |
| On-call monitoring | Status first, current values large, auto-refresh, readable from a distance. No hover-only information. |

Separate audiences get separate views rather than one screen that serves none of them.

## Filters and time range

- The time range, filters and selected tab live in the URL, so a view can be shared and reloaded. Read the `jbf-ui-data` skill for URL state.
- One time range control applies to the whole view. A chart with its own range says so in its title.
- Show the active range and time zone in words ("1–30 Nov 2026, Europe/London").
- Filters that apply to everything sit above the headline row; a filter that applies to one chart sits on that chart.
- Changing a filter keeps the old numbers visible but dimmed until the new ones arrive, rather than flashing every chart to a skeleton.

## Drill-down

- Every headline links to the view or table that explains it, with the same filters and range carried over.
- Clicking a bar, segment or point filters to it, when the project's library supports it; the selection is visible and clearable.
- Breadcrumbs or a back link show how the user got to a detail view.

## Grid

- Cards and charts sit on one grid with consistent gaps from the spacing tokens; charts in a row share a height.
- The headline row reflows to two columns, then one; charts go full width below the tablet breakpoint. The `jbf-ui-layout` skill owns the reflow rules and the sweep.
- Wide tables scroll on their own axis inside their card, never the page.
