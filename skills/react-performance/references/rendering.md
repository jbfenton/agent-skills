# Rendering and JavaScript

The lowest-impact category. Work here when the trace shows long tasks in rendering, layout or the app's own JavaScript.

## Rendering

- **Long lists:** virtualize lists of hundreds of rows, or let the browser skip off-screen work with `content-visibility: auto` and a `contain-intrinsic-size`.
- **Hydration flicker:** values only the client knows (theme, saved preferences) set by a small inline script before paint, not by an effect after hydration. Suppress a hydration warning only for values that are expected to differ (timestamps), on that element only.
- **Hidden but kept UI:** React's `<Activity mode="hidden">` (React 19.2+) keeps state and DOM for a hidden tab or panel without rendering it as visible work.
- **Conditional rendering:** `{count && <Badge />}` renders `0` when the count is zero. Use a comparison or a ternary when the left side can be a falsy number.
- **Animated SVGs:** animate a wrapping element with transforms rather than the SVG's own attributes, and trim excessive path precision from exported SVGs.
- **Batch style changes:** change a class or `cssText` once instead of setting several style properties, and read layout (`offsetHeight`, `getBoundingClientRect`) before writing, never in alternation inside a loop.
- **Passive listeners** for scroll and touch handlers that don't call `preventDefault`. Share one global listener (resize, online status) instead of one per component.

## JavaScript hot paths

Only for code the profile shows running often:

- repeated lookups in arrays become a `Map` or `Set` built once
- several `filter`/`map` passes over a large array become one loop or a `flatMap`
- regular expressions and other constant objects are created once, outside the loop
- return early, and compare lengths before comparing contents
- find a min or max with one loop, not a sort
- results of pure, repeated calculations are cached in a module-level `Map`
- `localStorage` reads are cached in memory
- low-priority work goes to `requestIdleCallback`
