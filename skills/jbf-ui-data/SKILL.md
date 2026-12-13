---
name: jbf-ui-data
description: Designs how a React or Next.js feature loads, caches, changes and holds its data (server data, URL, form and client state, the server/client boundary), then builds it with the APIs of the framework version the project runs. Use when building or changing a feature that fetches or mutates data, adding server actions or route handlers, choosing where state lives, or fixing stale data and caching.
---

# App data

Every piece of data in a feature has one **owner** and one **refresh rule**: where it comes from, who holds it, how it stays fresh, and what changes it. Decide those before writing code, then build them with the patterns of the framework version this project actually runs.

**The project wins.** Follow the data libraries, folder conventions and patterns the project already uses. **The installed version wins over this skill.** When the project's Next.js, React or data library behaves differently from these references, read that version's documentation and follow it.

## 1. Find what's already true

- **Framework and version** from `package.json`: Next.js (App Router `app/` or Pages Router `pages/`), or a client-rendered app (Vite, CRA, Remix SPA mode). For Next.js, note the major version, whether `cacheComponents` is enabled in `next.config.*`, and whether the project uses `proxy.ts` or `middleware.ts`.
- **Data libraries:** React Query, SWR, Apollo/urql, a global store (Zustand, Redux, Jotai), a form library, a URL-state helper (`nuqs`).
- **Existing features:** how two nearby features fetch, cache and change their data. Match them unless they show a failure listed in `references/placement.md`.
- **Auth:** how the project reads the current user on the server, and how existing actions or API routes check it.

This step is done when the version, the libraries and the pattern of one existing feature are written down.

## 2. Map the data

List every piece of data the feature reads or changes. For each, record:

| Data | Source | Read by | Personal or shared | Freshness | Changed by |
|---|---|---|---|---|---|

Then give each piece an owner with the rules in `references/placement.md`: server-rendered data, client-side server state, URL, form, local component state, or shared client state.

This step is done when every row has an owner and a refresh rule.

## 3. Design the loading

- **Next.js App Router:** read `references/nextjs.md`. Fetch on the server by default. Start independent requests together. Put slow or personal parts behind Suspense boundaries with a loading state that holds the layout. Keep `"use client"` on the smallest interactive leaves, and pass them only the fields they render.
- **Client-rendered apps:** read `references/client-data.md`. Load server data through the project's data library, with keys that include every input, and start independent queries together.

For every screen, decide what the loading, empty and error states show. Every route segment that fetches has an error state the user can recover from.

## 4. Design the changes

Read `references/mutations.md`. For each mutation, decide:

- the entry point: server action, route handler, or API call from the client
- authentication and authorization, checked inside the entry point itself
- validation of every input on the server
- exactly what it refreshes: tags, paths or query keys
- whether the UI updates optimistically, and how it rolls back
- how errors reach the user

## 5. Build

Build with the project's patterns and the version's APIs. Keep these from the start:

- independent awaits run together (`Promise.all`), never one after another
- each request starts as early as possible and is awaited where its result is needed
- server data is never copied into `useState` or a global store
- URL-worthy state (filters, tabs, pages, selected item) lives in the URL
- icon and component libraries are imported in the way that loads only what's used (`references/nextjs.md` for Next.js; the `jbf-ui-performance` skill's `references/bundle.md` otherwise)

## 6. Check

In a real browser, against the dev server or a production build:

- load the feature on a throttled network and confirm the loading states hold the layout and the slow parts stream in
- read the network panel: no request waits on another that it doesn't depend on
- force the error and empty states (a failing endpoint, an empty account) and confirm each renders
- run every mutation, then confirm every place that shows the changed data updates, including after a reload
- sign in as two different users and confirm neither sees the other's data, which catches personal data in a shared cache. With only one account available, review every cached function and cached fetch instead, confirm none reads cookies, headers or the session (directly or through a helper), and report that the live check wasn't possible
- watch the console for hydration warnings, and the server log for errors

If no browser tool is available, stop and tell the user the flow can't be checked yet. Ask whether to enable one or finish unverified.

## Done

The final reply contains:

- the framework version and libraries found, and which version's rules were followed
- the data map from step 2, with owners and refresh rules
- the mutations, each with its auth check and what it refreshes
- the result of each check in step 6, including the two-user check or the review that replaced it
