# Changing data

A mutation is a public endpoint, whatever it looks like in the code. A server action is reachable by anyone who can send a POST request to the page, whether or not the button that calls it is visible.

## Every entry point, every time

Inside the server action or route handler itself, in this order:

1. **Authenticate:** read the session the way the project does. No session, no change.
2. **Authorize:** check that this user may change this record (owns it, has the role). Load the record and check it; never trust an id from the client to belong to them.
3. **Validate:** parse every input with the project's schema library (Zod, Valibot) or explicit checks. `FormData` values are strings or files of any size, typed by nobody.
4. **Change the data.**
5. **Refresh what changed** (below).
6. **Return a result the UI can show:** `{ ok: true }`, or `{ ok: false, error, fieldErrors }`. Throw only for unexpected failures, which the nearest error boundary catches.

Checks done only in the page, the layout or the proxy don't protect the action.

## Choosing the entry point

| Entry point | Use for |
|---|---|
| **Server action** (`"use server"`) | Mutations from the app's own UI in Next.js. Works with forms before JavaScript loads. |
| **Route handler** (`app/**/route.ts`) | Webhooks, endpoints other clients call, file downloads, anything needing a specific HTTP method or response. |
| **API call from the client** | Client-rendered apps, through the data library's mutation (`client-data.md`). |

## Refreshing

List what shows the changed data, then refresh exactly that:

- **Next.js 16:** `updateTag(tag)` in the server action when the user must see their own change immediately; `revalidateTag(tag, 'max')` when a moment of stale data is fine, or from a route handler; `revalidatePath` when a whole path is affected; `refresh()` for request-time parts of the current page. See `nextjs.md`.
- **Next.js 15:** `revalidateTag(tag)` and `revalidatePath(path)`.
- **Client data libraries:** invalidate the query keys.

After a create, `redirect()` to the new record from the server action. `redirect()` works by throwing, so call it outside any `try`/`catch`.

## The UI side

- **Forms:** `<form action={serverAction}>` works before hydration. Use `useActionState` to show the returned errors and pending state, and `useFormStatus` in the submit button.
- **Buttons outside forms:** call the action inside `startTransition` to get a pending state without blocking input.
- **Optimistic updates:** `useOptimistic` for server actions, or the data library's pattern for client mutations. Roll back and tell the user on failure.
- Disable the trigger while pending, or make the mutation idempotent so a double submit can't create two records.

## Work after the response

Logging, analytics and emails that the user doesn't wait for go in `after()` (from `next/server`) in Next.js, or a queue, so they don't delay the response.
