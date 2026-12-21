# Dashboard checks

## Reconcile the numbers

For each headline number:

1. Run the card's formula directly against the source (a SQL query, an API call or a script) for a fixed range, such as last full week.
2. Set the dashboard to the same range and filters and compare.
3. If another screen, export or report shows the same metric, compare that too.
4. Record each result: metric, range, expected, shown, match.

A mismatch is a bug in the definition or the code, never a rounding note. Common causes: time zone boundaries, the current partial period, excluded test data, double counting through joins, and a cache older than its freshness.

Running a query against production data needs the user's go-ahead. Prefer a replica, a staging copy or seeded data.

## Render every state

Force each state and capture it: through the project's mocks (MSW, fixtures, Storybook), query parameters, or by pointing the data layer at an empty or failing source.

- loading, empty, partial period, error on one chart only, stale data
- a long category name, a value of zero, a very large value, a negative change
- a range with one data point

Check that one failing chart leaves the rest working.

## Captures

Save into `.design-review/dashboard/`:

- the full view at 1440px and 390px, in each theme the project has
- each state above
- the drill-down from one headline to its detail

Look at each capture: every number has a unit and a comparison, colors match their series across charts, nothing is clipped, and the reflow follows the `jbf-ui-layout` sweep.

## Refresh performance

- Time the first load and a filter change with the browser's network panel or the project's tracing. Record the slowest request.
- List the queries one refresh runs. Flag any that scans a large table, runs once per chart for the same data, or hits the primary production database on every view.
- Auto-refresh intervals match the cards' freshness; a chart that updates daily doesn't poll every 10 seconds.
- Expensive metrics need pre-aggregation (a summary table, a materialized view or a cache). Recommend it and hand it to the backend; building the pipeline is outside this skill.
- Speed fixes on the frontend follow the `jbf-ui-performance` skill.
