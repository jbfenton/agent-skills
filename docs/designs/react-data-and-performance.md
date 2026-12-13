# Design: data, state and performance skills (React and Next.js)

Renamed on 2026-12-14: `app-data` is now `jbf-ui-data`, `react-performance` is now `jbf-ui-performance`. This doc keeps the names used when it was written.

Status: built in `skills/app-data/` and `skills/react-performance/` (2026-12-13). Next.js 16 caching and mutation APIs checked against the official docs that day.

This covers what was left out of `ui-components`: where data and state live across an app, how Next.js loads, caches and changes data, and how to make a React app fast. It proposes **two skills**, `app-data` and `react-performance`, because they are reached in different moments: one while building a feature, the other when something is slow.

## The jobs

### `app-data`: building a feature's data flow

When an agent builds a feature that reads or changes data, it decides, for each piece of data:

- where it comes from
- where it is fetched
- how it is cached and refreshed
- how it is changed
- where any client state lives

It then builds that flow with the patterns of the framework version the project actually runs.

It prevents these failures:

- **Waterfalls:** awaits in sequence that could run together, and components that each fetch on their own one after another.
- **Duplicated server data:** API results copied into `useState` or a global store, where they go stale.
- **Over-globalized state:** a global store holding things only one screen uses, or things the URL should hold (filters, tabs, pages).
- **Effect-driven data:** `useEffect` fetching or syncing state that the framework or a data library should own.
- **Leaky boundaries:** `"use client"` at the top of a route, or whole database records passed into client components.
- **Stale or wrong caching:** a caching model from an older Next.js version, mutations that never refresh what they changed, and personal data cached for everyone.
- **Unguarded mutations:** server actions that skip authentication and validation because they don't look like API routes.

### `react-performance`: making it fast, with numbers

When something is slow, or before a release, the agent measures first. It finds the biggest cost, fixes it by the highest-impact category, and measures again. Every change comes with before and after numbers.

It prevents these failures:

- **Guess-tuning:** sprinkling `useMemo`, `memo` and `useCallback` without a profile showing a re-render problem.
- **Wrong order:** micro-optimising loops while a request waterfall or a 600 KB bundle dominates the load.
- **Unproven wins:** changes reported as faster with no measurement.

## Where they sit

| Skill | Owns |
|---|---|
| `ui-components` | A component's props, its parts and its local state |
| **`app-data`** | Data and state across a feature or app: fetching, caching, mutations, URL, form and global state, and the server/client boundary |
| **`react-performance`** | Measuring and fixing speed: loading, bundle, server time, re-renders, rendering |

`app-data` carries the few structural rules that make new code fast from the start, such as parallel fetches and small client props. `react-performance` holds the full catalogue, ordered by impact, for when measurement shows a problem.

## Proposed shape

```
skills/app-data/
├── SKILL.md
└── references/
    ├── placement.md        # the data and state map: server data, URL, form, local, shared client state, and the choice rules
    ├── nextjs.md           # App Router: server/client boundary, fetching, streaming, route files, version-specific caching and mutations
    ├── client-data.md      # SPA and client-side server state: React Query or SWR, keys, invalidation, optimistic updates
    └── mutations.md        # server actions and route handlers: auth, validation, revalidation, errors, redirects

skills/react-performance/
├── SKILL.md
└── references/
    ├── measure.md          # how to measure: Web Vitals and traces in the browser, build output and bundle analysis, React Profiler, server timing
    ├── loading.md          # waterfalls, streaming, preloading, third-party scripts (highest impact)
    ├── bundle.md           # barrel imports, dynamic imports, conditional loading, analyzable paths
    ├── server.md           # per-request dedupe, cross-request caching, serialization size, non-blocking work, shared module state
    ├── rerenders.md        # derived state, subscriptions, memo when profiled, transitions, deferred values, refs for transient values
    └── rendering.md        # long lists, hydration, conditional rendering pitfalls, SVG, hot-path JavaScript (lowest impact)
```

### `app-data` steps

1. **Find what's already true.** Find the framework and its version: the Next.js App Router or Pages Router, or Vite/SPA. Find the data libraries in use: React Query, SWR, a store, a form library. Find how existing features fetch and change data. Follow `nextjs.md` for the version: when the project runs a Next.js newer than the reference, the installed version's docs win.

2. **Map the data.** For each piece of data the feature uses, record:
   - its source
   - who reads it
   - whether it's personal or shared
   - how fresh it must be
   - what changes it

   Then place each piece with the rules in `placement.md`. This step is done when every piece has an owner and a refresh rule.

3. **Design the loading.** Decide:
   - which fetches run on the server
   - which run in parallel
   - where Suspense boundaries stream slow parts
   - what each loading and error state shows

   Push `"use client"` down to the leaves, and pass client components only the fields they use.

4. **Design the changes.** For each mutation, decide:
   - the entry point (a server action, route handler or API call)
   - its authentication and validation
   - what it refreshes
   - whether the UI updates optimistically
   - how it reports errors

   Follow `mutations.md`.

5. **Build** with the project's patterns and the version's APIs.

6. **Check:**
   - Exercise the flow in a browser: load, error, empty and slow network states.
   - Run a mutation and confirm that everything showing the changed data updates.
   - Confirm personal data isn't served from a shared cache.
   - Confirm no request waterfall shows in the network panel.

### `react-performance` steps

1. **State the complaint as a number.** Examples: "the product page's Largest Contentful Paint on mobile", "typing lag in search", "the dashboard's server response time". If the user gave no target, propose one.
2. **Measure.** Follow `measure.md` and record a baseline under the same conditions the after-measurement will use: device emulation, network throttling, a production build.
3. **Find the biggest cost.** Read the trace, the bundle report or the profile, and name the category it falls in. Work in impact order: loading, then bundle, server, client data, re-renders, rendering, and JavaScript last.
4. **Fix one thing.** Read the reference for that category, make one change, and measure again. Keep the change only if the number moved.
5. **Repeat** until the target is met, or the remaining costs are small next to it.
6. **Report:** a before/after table for each change, the measurement conditions, and the changes tried and reverted.

**Completion criterion:** the target is met, or the remaining costs are listed by size with what fixing each would take.

## Out of scope

- Pages Router specifics, beyond detecting it and pointing to the right docs.
- Setting up state libraries from scratch (Redux, Zustand, Jotai). The skill follows the project's choice, and gives a choice rule only when none exists.
- Infrastructure performance: CDN, edge config and hosting costs belong to the cloud and infrastructure groups.
- Component API design (`ui-components`).
- React Native.

## Decisions

All taken as recommended on 2026-12-13.

1. **How to split.** Two skills, `app-data` and `react-performance` (recommended). The alternatives are three skills (state, Next.js and performance) or one combined skill. State and Next.js data loading are the same decision, "where does this data live and how does it move", so splitting them would force an agent to load both for every feature. Performance is reached at a different moment and has its own measure-first loop.
2. **Names.** `app-data` and `react-performance` (recommended). Alternatives for the first are `data-flow`, `react-data` and `nextjs-data`. "App" keeps it from sounding Next-only, since SPAs use it too.
3. **Next.js versions.** Target the current App Router, with Next.js 15 and 16 (Cache Components) as the main path. Detect the version and branch on it, and treat the installed version's docs as the authority when they disagree with the reference (recommended). The alternative is to support only the latest major version.
4. **State libraries.** Follow whatever the project uses. When there's nothing, prefer the framework (server components, URL state) and React Query for client-side server state, and add a global store only for truly shared client state, asking first (recommended). The alternative is to name one default store.
5. **Measurement tools.** Plain Markdown, no scripts. The agent uses the browser tool's performance trace, Lighthouse when it's available, the build output and bundle analyzer, and the React Profiler (recommended). The alternative is to ship a small measurement script.
6. **Pruning the rules.** Keep roughly 30 high-impact rules, rewritten in our own words and grouped by category. Drop most JavaScript micro-optimisations unless a profile shows a hot path (recommended). The alternative is to cover the full catalogue.
7. **Structural rules in `app-data`.** Carry a short "fast by construction" list in `app-data`: parallel fetches, streaming slow parts, client leaves, small client props, direct imports for icon libraries (recommended). The alternative is to keep every performance rule only in `react-performance`.
8. **Where measurements go.** `.perf-review/`, holding the baseline and after numbers plus traces, kept separate from `.design-review/` (recommended). The alternative is to share `.design-review/`.
