# Charts

## Chart by question

| Question | Chart |
|---|---|
| What is the value now? | Stat card: value, unit, change, small trend line |
| How has it changed over time? | Line (continuous), or columns for a few discrete periods |
| How do categories compare? | Horizontal bar, sorted by value |
| What is the share of a whole? | Stacked bar or a single 100% bar; a donut only for two or three parts |
| How is it distributed? | Histogram or box plot |
| Are two measures related? | Scatter |
| How does it vary across two dimensions? | Heatmap |
| Where do people drop off? | Funnel as horizontal bars, with the rate between steps |
| Is it within its normal range? | Line with a shaded band, or a bullet chart against a target |
| What are the exact values? | Table |

When two charts fit, pick the one people read faster: position along a common axis beats length, which beats angle and area.

## Encoding rules

- **Bars start at zero.** A line can start elsewhere when the change is the point, and the axis says so.
- **One axis per chart.** Two measures on different scales get two charts that share the time axis, not a dual axis.
- **Flat and 2D.** No 3D, shadows on marks, or decorative gradients.
- **Label directly** when there are few series: the name at the end of the line beats a legend.
- **Few series.** More than five to seven lines or slices becomes a "top N plus Other" or small multiples.
- **Sort categories** by value unless the order means something (time, stages, rankings).
- **Gaps are gaps.** Missing data shows as a break in the line, never a drop to zero.
- **Same metric, same scale.** Charts meant to be compared side by side share their axis range.

## Color

When the project has no chart palette, design one and add it as tokens through `jbf-ui-tokens` (projects with shadcn-style `--chart-*` variables point those at it):

- **Categorical:** five to eight hues, distinguishable with common color blindness (check with a simulator), ordered so the first few are the most distinct.
- **Sequential:** one hue from light to dark; **diverging:** two hues meeting at a neutral midpoint.
- **Status:** good, warning and bad, kept separate from the categorical set.
- Every mark color reaches 3:1 contrast against the chart background, in each theme; a theme may need its own values.

Using the palette:

- Colors come from the chart tokens: categorical for series, sequential for magnitude, diverging around a meaningful midpoint, status for good, warning and bad.
- A series keeps its color on every chart in the view.
- Status colors are used only for status. A series isn't red because red was next in the palette.
- Highlight one thing by graying the rest, not by adding another bright color.

## Numbers and units

- Format with the user's locale (`Intl.NumberFormat`): thousand separators, decimals, currency.
- Abbreviate large values consistently (12.4k, 3.1M), with the full value in the tooltip or table.
- Round to the precision a decision needs; 2 significant digits is often enough for a headline.
- Every axis and stat card states its unit. Percent changes and percentage-point changes are labeled differently.
- Use tabular figures (`font-variant-numeric: tabular-nums`) in tables and stat cards so digits line up.
- Dates follow the locale and show the time zone where it matters.

## States

| State | Shows |
|---|---|
| Loading | A skeleton with the chart's real size, so the grid doesn't jump |
| Empty | "No orders in this period" and, where useful, a way to widen the range |
| Partial period | The incomplete period marked (dashed line, lighter bar, "so far") |
| Error | What failed, a retry, and the rest of the dashboard still working |
| Stale | The last update time, highlighted once it is older than the card's freshness |

## Accessibility

- Every chart has a text title stating the question or finding, and an accessible name.
- The values are reachable without seeing the chart: a data table behind a toggle, or a summary sentence ("Orders rose 12% to 4,210").
- Color is never the only signal: pair it with labels, patterns, line styles or icons; status uses text or an icon as well.
- Tooltips open on keyboard focus as well as hover, and nothing is only in a tooltip.
- Motion in chart transitions respects reduced motion.
- The full audit belongs to the `jbf-ui-audit` skill.
