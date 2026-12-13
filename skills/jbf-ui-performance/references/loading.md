# Loading

Each round trip that waits on another adds its full latency. These fixes usually give the largest wins.

- **Run independent work together.** Sequential `await`s for unrelated data become one `Promise.all`. When only part of the work depends on an earlier result, start everything that doesn't, then await the dependent pair.
- **Await where the value is used.** Start a request early and await it inside the branch that needs it, so early returns (not found, not signed in) skip it.
- **Check cheap conditions first.** A synchronous check (a missing id, a feature flag already in memory) goes before any awaited call.
- **Split nested fetching.** A parent that awaits its data before rendering children that fetch their own creates a chain. Fetch both in the parent with `Promise.all`, or let each run in parallel behind its own Suspense boundary.
- **Stream.** Wrap slow sections in Suspense so the shell and the fast parts arrive first. Pass promises down and await inside the boundary.
- **Client queries:** queries in a parent and a child run one after another; the same resource fetched by two components without a shared key runs twice. Fix them with the `jbf-ui-data` skill's `references/client-data.md`.
- **API routes and handlers:** start every independent promise at the top, await at the end.
- **Discover early.** Preload the LCP image and critical fonts (`priority` on the Next.js image, `preload` from `react-dom`, `<link rel="preload">`). Preconnect to origins the page will need.
- **Prefetch likely next steps:** on link hover or focus, start the next route's data or code.
- **Third-party scripts:** analytics, chat and tag managers load after the page is interactive (`next/script` with `strategy="lazyOnload"` or `afterInteractive`, or `defer`/`async`). A script in the critical path needs a measured reason to stay there.
- **Layout shift:** reserve space for images, embeds and late content (width and height, `aspect-ratio`, skeletons the same size as the content).
