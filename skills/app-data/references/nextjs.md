# Next.js App Router

Written against Next.js 16 (checked 2026-12-13), with notes for 15. Check the installed version first; when it differs, the official docs for that version win over this file.

## Server and client components

- Everything in `app/` is a server component until a file says `"use client"`. Server components can be `async`, read the database, use secrets and send no JavaScript for themselves.
- `"use client"` marks a boundary: that file and everything it imports run in the browser too. Put it on the smallest component that needs state, effects, event handlers or browser APIs. A client component can still render server components passed in as `children`.
- Props crossing the boundary are serialized into the page. Pass the fields the client component renders (`name`, `avatarUrl`), not whole records. Never pass anything secret.
- Code that must never reach the browser (database clients, secret keys) goes in modules that start with `import "server-only"`.

## Route files

Each route segment can have:

| File | Role |
|---|---|
| `page.tsx` | The route's UI |
| `layout.tsx` | Shared UI that stays mounted across child routes |
| `loading.tsx` | The Suspense fallback for the segment |
| `error.tsx` | An error boundary (a client component) with a retry |
| `not-found.tsx` | UI for `notFound()` |
| `route.ts` | A route handler (HTTP endpoint) |

Parallel routes (`@slot` folders) render independent panels with their own loading and error states. Intercepting routes (`(.)folder`) show a route as a modal over the current page while keeping a full page at the real URL.

`params` and `searchParams` are Promises: `const { id } = await params`. So are `cookies()` and `headers()`.

## Fetching

- Fetch in the server component that renders the data. Requests for the same data in one render can be deduplicated with React's `cache()` around the data function; pass primitive arguments so repeated calls match.
- **Start independent work together.** `const [order, customer] = await Promise.all([getOrder(id), getCustomer(cid)])`. When one request needs another's result, chain only that pair.
- **Start early, await late.** Begin a request at the top of the component and `await` it inside the branch that uses it, so a cheap early return doesn't pay for it.
- **Stream slow parts.** Wrap a slow section in `<Suspense fallback={…}>` so the rest of the page renders first. Pass the promise down and await it inside the boundary, rather than awaiting above it.
- Components that read `cookies()`, `headers()` or `searchParams` are request-time work. With Cache Components, reading them outside a Suspense boundary is reported as an error to fix, not a warning. Fix it one of three ways: move the reading component inside `<Suspense>`, read the value outside a cached function and pass it in as an argument, or cache the access with `"use cache: private"`.

## Caching

### Next.js 16 with `cacheComponents: true`

Caching is opt-in. Pages, layouts and route handlers run per request unless something is marked cached.

- **`"use cache"`** as the first statement of an async function or component (or at the top of a file) caches its result. Its arguments become part of the cache key.
- **`cacheLife(profile)`** from `next/cache` sets how long: `'hours'`, `'days'`, `'max'`, or an object such as `{ stale: 60 }`. Pair every `"use cache"` with one; otherwise the default profile applies.
- **`cacheTag('orders')`** labels the cached result so a mutation can refresh it.
- **Personal data:** plain `"use cache"` cannot read `cookies()`, `headers()` or `searchParams`. Read them outside and pass the values in as arguments, or use `"use cache: private"`, which runs per request and never shares results between users across the server cache.
- Static parts of a page are prerendered into a shell; dynamic parts stream in behind their Suspense boundaries.

### Next.js 15, or 16 without Cache Components

- `fetch` is not cached by default. Opt in per request: `fetch(url, { cache: 'force-cache' })`, `{ next: { revalidate: 3600 } }`, or `{ next: { tags: ['orders'] } }`.
- Non-fetch data (database calls) is cached with `unstable_cache` or not at all.
- Route segment options (`export const revalidate = 60`, `export const dynamic = 'force-dynamic'`) set a segment's behavior.

### Either way

- Personal data never goes in a cache shared between users.
- Every cached value has a refresh path: a tag the mutations call, or a lifetime that matches the data map's freshness rule.

## Refreshing after a change

All from `next/cache`:

| Call | Where | Effect |
|---|---|---|
| `updateTag(tag)` | Server actions only | Expires the tag now; the next read waits for fresh data. Use when the user must see their own change immediately. |
| `revalidateTag(tag, profile)` | Server actions and route handlers | Marks the tag stale. With `'max'`, the next read serves the old value while fresh data loads. In 16 the profile argument is required. |
| `revalidatePath(path, type?)` | Server actions and route handlers | Refreshes everything rendered under a path. Coarser than tags. |
| `refresh()` | Server actions only | Reruns the current route's request-time work without touching cached data. |

On the client, `router.refresh()` rerenders the current route from the server.

## Proxy

In 16, request interception lives in `proxy.ts` (exporting `proxy`), on the Node.js runtime. `middleware.ts` still works for the edge runtime but is deprecated. Keep it thin: redirects, rewrites and cheap auth gates. Proxy is never the only check: its matcher can miss routes (server actions post to the page's own URL), and proxy-only auth has been bypassed before. Authorize again inside every page, server action and route handler, as `mutations.md` lays out.

## Imports that load only what's used

Some icon and component libraries export thousands of modules from one entry file. In Next.js, list them in `optimizePackageImports` in `next.config.*` (several popular ones are optimized by default) and keep normal imports. Elsewhere, import from the library's per-component path when it ships types for it.

## Pages Router

For `pages/` projects, data loads through `getServerSideProps`, `getStaticProps` and API routes. The placement and mutation rules still apply; take the APIs from the Pages Router docs for the installed version.
