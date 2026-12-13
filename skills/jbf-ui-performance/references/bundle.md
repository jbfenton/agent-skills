# Bundle

Read the bundle report for the measured route first and fix its largest modules.

- **Entry files that re-export everything.** Icon sets, component kits and utility libraries with one entry file can pull in thousands of modules. In Next.js, list the package in `optimizePackageImports`; elsewhere, import from per-module paths when the package ships types for them. The project's own `index.ts` re-export files cause the same cost inside the app.
- **Load heavy components when needed.** Editors, charts, maps and dialogs not shown on load go behind `next/dynamic` or `React.lazy` with Suspense. Set `ssr: false` only for components that can't render on the server.
- **Load features when activated.** Code behind a toggle, a tab or a permission is imported inside the handler that turns it on (`await import(…)`).
- **Keep paths analyzable.** Dynamic `import()` and file reads with fully variable paths make the bundler include every candidate file. Use a fixed map of paths instead.
- **Keep server code on the server.** A `"use client"` placed high in the tree ships everything below it. Move it to the interactive leaves (see the `jbf-ui-data` skill).
- **Replace or trim large dependencies** the report shows: a date library for one format call, a full utility library for two functions. Prefer platform APIs (`Intl`, `structuredClone`, `Array.prototype` methods).
- **Defer non-critical client libraries** (analytics, error reporting) until after hydration.
