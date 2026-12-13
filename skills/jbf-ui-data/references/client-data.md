# Server data on the client

For client-rendered apps, and for the parts of a Next.js app that must refresh in the browser. Examples use React Query (TanStack Query v5); SWR has the same ideas with different names.

## Queries

```tsx
const invoices = useQuery({
  queryKey: ["invoices", { status, page }],
  queryFn: () => api.invoices.list({ status, page }),
  staleTime: 30_000,
})
```

- **The key holds every input.** If the function reads `status` and `page`, the key contains both. A missing input means two different requests share one cache entry.
- **Shape keys as a hierarchy:** `["invoices"]`, `["invoices", id]`, `["invoices", { status, page }]`. Invalidating `["invoices"]` then refreshes all of them.
- **Set `staleTime` from the data map.** The default of 0 refetches on every mount and window focus; most data can be a little stale.
- **Keep the fetch function in one place** per resource (`api.invoices.list`), and wrap queries in small hooks (`useInvoices(filters)`) that every component uses, so keys stay consistent.
- Read `isPending`, `isError` and `data` and render every state. A query with no error UI fails silently.

## Avoiding waterfalls on the client

- Queries in one component run together. Queries in a parent and a child run one after another when the child only mounts after the parent's data arrives. Lift independent queries to the parent, or start them together with `useQueries`.
- Start a route's queries before its component renders: in the router's loader, or with `queryClient.prefetchQuery` on link hover or focus.
- With Suspense (`useSuspenseQuery`), put sibling queries under one boundary only when they should appear together.

## Mutations

```tsx
const archive = useMutation({
  mutationFn: (id: string) => api.invoices.archive(id),
  onSettled: () => queryClient.invalidateQueries({ queryKey: ["invoices"] }),
})
```

- **Invalidate what changed**, using the key hierarchy. `onSettled` runs after success and failure, so the cache matches the server either way.
- **Optimistic updates**, when the change is likely to succeed and waiting would feel slow:
  1. In `onMutate`, cancel outgoing queries for the key, save the current value, and write the expected value.
  2. In `onError`, restore the saved value and tell the user.
  3. In `onSettled`, invalidate to load the real value.
- Disable the trigger while `isPending`, or make the mutation safe to repeat.

## Hydrating from the server

In Next.js, when a client component needs both server-rendered first paint and browser refreshes, prefetch on the server and pass the cache down with the library's hydration boundary, rather than fetching the same data twice.

## Things that aren't server state

Stored browser data (`localStorage`) is client state. Version its shape (`{ v: 2, … }`), store only what's needed, and read it once on startup, not on every render.
