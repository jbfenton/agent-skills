# Measuring

Always measure a production build (`next build && next start`, `vite build && vite preview`). Development builds are much slower and misleading.

## Page load and interactions

- **Lighthouse**, when available: `npx lighthouse <url> --form-factor=mobile --output=json --output-path=.perf-review/<name>.json`, or `--preset=desktop`. Read LCP, CLS, TTFB, Total Blocking Time and the LCP element. It throttles CPU and network for you; keep the same settings for every run. A page-load run has no interactions, so it can't measure INP: Total Blocking Time is only a hint. Measure INP by performing the interaction in the browser and reading event timing.
- **The browser tool:** load the page with the browser's own throttling, then read Web Vitals in the page with a `PerformanceObserver` for `largest-contentful-paint`, `layout-shift` and `event` entries (event timing gives interaction latency). Record which element was the LCP element.
- **Network panel or resource timing** (`performance.getEntriesByType('resource')`): read the request order. Requests that start only after another finishes, without needing its result, are a waterfall.

## Bundle size

- The build output, when it reports per-route JavaScript sizes.
- A bundle analyzer: `@next/bundle-analyzer` for Next.js, `rollup-plugin-visualizer` for Vite, or `source-map-explorer` on built files with source maps. Run it with `npx` where possible; ask before adding it to `package.json`.
- Record the JavaScript sent for the measured route, compressed, and the largest modules in it.

## Server time

- `curl -o /dev/null -s -w '%{time_starttransfer}\n' <url>` for TTFB, three runs, median.
- Add timing around data calls (log durations, or a `Server-Timing` response header) to see which call dominates. Remove the instrumentation afterwards.

## Re-renders and interaction cost

- **React Profiler:** standard production builds switch profiling off, so `onRender` never fires there. Use a profiling build (`next build --profile`; in Vite, alias `react-dom/client` to `react-dom/profiling`), or a development build for relative render counts only, and record which one you used. Wrap the slow area in `<Profiler id="…" onRender={…}>` temporarily and log `actualDuration` and the commit count for the interaction, or use the React DevTools Profiler when the browser has it.
- Record how many times each component rendered during one interaction, and the longest commit.
- Remove temporary profilers before finishing.

## Recording

`.perf-review/measurements.md`:

```markdown
# <metric> on <page or interaction>
Conditions: <build, device emulation, network, cache, data>

| Change | Run 1 | Run 2 | Run 3 | Median | Kept |
|---|---|---|---|---|---|
| Baseline | | | | | — |
```

A difference smaller than the spread between runs is noise.
