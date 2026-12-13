---
name: jbf-ui-performance
description: Measures a React or Next.js app's speed, finds the biggest cost, fixes it in order of impact and proves each change with before and after numbers. Use when a page loads slowly, an interaction lags, the bundle is large, server responses are slow, or before a release that needs a performance check.
---

# React performance

Performance work is **measure, fix one thing, measure again**. A change counts only when the number moves. Fix costs in order of size: a request waterfall or a heavy bundle outweighs every micro-optimisation in the codebase.

## 1. State the complaint as a number

Turn the complaint into a metric, a page or interaction, and conditions:

- page load: Largest Contentful Paint (LCP), Cumulative Layout Shift (CLS), Time to First Byte (TTFB)
- interaction: Interaction to Next Paint (INP), or the duration of one named interaction
- size: JavaScript sent for a route
- server: response time of a route or endpoint

If the user gave no target, propose one (for example LCP under 2.5s and INP under 200ms on a mid-range phone) and say so.

## 2. Measure the baseline

Follow `references/measure.md`. Measure a **production build**, under conditions you will repeat exactly for every later measurement: device emulation, network throttling, cache state, the same URL and data. Take three runs and use the median. Write the baseline to `.perf-review/measurements.md`, and tell the user to add `.perf-review/` to `.gitignore`.

If no browser tool is available, measure what the shell can (build output, bundle report, server timing with `curl`) and tell the user which metrics are unmeasured.

## 3. Find the biggest cost

Read the trace, the bundle report or the profile, and name what dominates the metric. Place it in a category, in this order of typical impact:

| # | Category | Reference |
|---|---|---|
| 1 | Loading: request waterfalls, missing streaming, late discovery, third-party scripts | `references/loading.md` |
| 2 | Bundle: JavaScript sent that the route doesn't need | `references/bundle.md` |
| 3 | Server: slow data, repeated work, large serialized props, blocking side work | `references/server.md` |
| 4 | Client data: query waterfalls, duplicate requests, missing prefetch | the `jbf-ui-data` skill's `references/client-data.md` |
| 5 | Re-renders: components rendering more often or doing more work than needed | `references/rerenders.md` |
| 6 | Rendering and JavaScript: long lists, hydration, layout thrash, hot loops | `references/rendering.md` |

Work the highest category that has a real cost in the measurement. Lower categories wait until it's fixed.

## 4. Fix one thing, then measure

Read the category's reference. Make one change, rebuild, and measure under the baseline's conditions. Record the result in `.perf-review/measurements.md`. Keep the change if the number improved beyond run-to-run noise; otherwise revert it and record that too.

## 5. Repeat

Return to step 3 with the new measurement. Stop when the target is met, or when what remains is small next to the target; then list the remaining costs by size with what fixing each would take.

## Done

The final reply contains:

- the metric, the target and the measurement conditions
- a table: change, metric before, metric after, kept or reverted
- the remaining costs, largest first, if the target wasn't met
- the path to `.perf-review/measurements.md`

A change reported without a measurement isn't finished.
