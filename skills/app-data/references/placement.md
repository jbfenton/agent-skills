# Where data and state live

Pick the first owner in this list that fits. Each one further down costs more to keep correct.

| Owner | Use for | Not for |
|---|---|---|
| **Server-rendered** (server components, loaders) | Data from the database or APIs that the page shows | Values that change on every keystroke |
| **URL** (path, search params) | Anything a reload, a shared link or the back button should keep: filters, sort, page, tab, selected item, search query | Secrets, large objects, values that change many times a second |
| **Form** (native form, form library) | Field values, validation messages, submit status | Data other screens need |
| **Local component state** | UI-only state one component reads: open, hover, a draft value | Anything siblings or other routes need |
| **Client-side server state** (React Query, SWR) | Server data in client-rendered apps, or data that must refresh or poll in the browser | Data a server component could load |
| **Shared client state** (context, a store) | Truly client-only state many distant components read: theme, an undo stack, a multi-step wizard's draft, a media player | Copies of server data; state only one screen uses |

## Rules

- **One owner per value.** A value stored in two places drifts. If two owners seem to need it, one of them derives it.
- **Derive, don't store.** Totals, filtered lists and "is anything selected" are computed from their owner during render.
- **Server data stays with its owner.** Copying a fetch result into `useState` or a store creates a copy nobody refreshes. Read it from the server component, the loader or the query hook every time.
- **The URL is state.** Reading filters from the URL means the server can render the filtered page directly, and links and the back button just work.
- **Personal or shared decides caching.** Data that depends on who is asking (their cart, their notifications) must never land in a cache shared across users.
- **Freshness decides refresh.** Write the rule down per piece: never changes, changes on deploy, changes when this feature mutates it (refresh by tag or key), changes elsewhere (time-based revalidation or polling), or live (subscription).

## Signs of a wrong owner

- `useEffect` that fetches data and puts it into state, in a framework that can load it on the server or through the data library.
- `useEffect` that copies a prop or a query result into state.
- A global store with a slice only one route reads.
- Filters or tabs that reset on reload.
- A loading spinner for data the server already had when it rendered the page.
- Two components fetching the same resource separately, with different results after a change.

## Choosing a library when the project has none

- Next.js App Router: server components plus the framework's caching cover most needs. Add React Query only for data that must refresh in the browser (polling, infinite scroll, highly interactive lists).
- Client-rendered apps: React Query, or SWR when the project prefers something smaller.
- Shared client state: React context for a few values that change rarely; a small store (Zustand or Jotai) when many components read state that changes often.

Ask before adding any of these dependencies.
