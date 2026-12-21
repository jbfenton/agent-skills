# Metric cards

Every number on the dashboard gets a card before it gets a chart. The card is the single source of truth for the number: the chart, the tooltip and the "how is this calculated" text all come from it.

## The card

```markdown
### Weekly active customers

- **Question:** Is the product being used more or less?
- **Decision:** Prioritize onboarding work when it falls for two weeks running.
- **Definition:** Customers with at least one completed order in the last 7 days.
- **Formula:** count(distinct customer_id) where order.status = 'completed' and order.completed_at in [now - 7d, now)
- **Grain:** customer; reported daily as a rolling 7-day window
- **Source:** `analytics.orders` (replica), via `getActiveCustomers()` in `lib/metrics.ts`
- **Comparison:** the same window one week earlier
- **Target:** 4,000 by end of quarter (from the user)
- **Freshness:** refreshed hourly; shows "Updated 14:00"
- **Time zone:** windows cut at midnight Europe/London
```

| Field | What it settles |
|---|---|
| Question | What someone wants to know. A card without one is cut. |
| Decision | What changes when the number moves. Optional for monitoring, required for a headline. |
| Definition | The plain-language meaning, including what is excluded (test accounts, refunds, internal users). |
| Formula | Exact enough that two people would write the same query. |
| Grain | What one row counts (user, order, request) and the reporting period. |
| Source | The table or API and the one function that computes it. |
| Comparison | Previous period, same period last year, or a baseline. A number alone can't be judged. |
| Target | A goal or threshold from the user, if one exists. Never invented. |
| Freshness | How often it updates, and how the screen shows its age. |
| Time zone | Where day, week and month boundaries fall. |

## Rules

- **One definition per name.** If two screens show "Active users", they call the same function. Two meanings get two names ("Active buyers", "Active visitors").
- **Compute once.** The formula lives in one function or view; the dashboard and any export call it. The chart never re-derives a metric in the component.
- **Ratios carry their parts.** A conversion rate shows or links to its numerator and denominator, and states what happens when the denominator is zero.
- **Partial periods are labeled.** The current day, week or month is incomplete; mark it, or compare it with the same elapsed slice of the previous period.
- **Counts versus sums.** State whether a number counts rows, distinct entities or a summed amount, and the currency and unit for amounts.
- **Normalize before comparing.** Annual plans shown monthly are divided by 12; mixed currencies are converted at a stated rate and date.
- **Leading and lagging.** Pair an outcome (revenue) with something that moves before it (trials started) when the dashboard is for acting early.

## Monitoring metrics

For operational dashboards:

- Measure what users feel: error rate and latency at a percentile (p95, p99) from the request path, not only whether a host is up.
- Thresholds come from the user or an existing SLO. With neither, show the trend and its normal range (for example the rolling mean with a band) instead of inventing a red line.
- Alerts belong to the monitoring system, not the dashboard. The dashboard links to them.
