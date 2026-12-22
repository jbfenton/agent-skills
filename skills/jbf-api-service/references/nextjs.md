# Next.js route handlers

Checked against the docs on 2026-12-22. Route handlers are `route.ts` files in the `app` directory that export functions named for HTTP methods.

## When the API belongs here

- **Yes:** endpoints the project's own Next.js app calls from the browser, webhooks the app receives, small public endpoints deployed with the app.
- **Often not needed:** data reads for Server Components can call the service layer directly, and form submissions can be server actions (`jbf-ui-data` owns that choice). Don't add a route handler only so a Server Component can `fetch` its own server.
- **No:** an API used by mobile apps, other services or the public that needs its own scaling, versioning and deploys. Build a standalone service (Fastify) and have the Next app call it.

## Shape

```ts
// app/api/orders/[orderId]/route.ts
import type { NextRequest } from "next/server";

export async function GET(_req: NextRequest, ctx: RouteContext<"/api/orders/[orderId]">) {
  const { orderId } = await ctx.params;            // params is a Promise
  const caller = await requireCaller();             // auth from cookies or headers
  const order = await getOrder(caller, orderId);    // service layer, in lib/ or server/
  return Response.json(order);
}
```

- Exported functions: `GET`, `HEAD`, `POST`, `PUT`, `PATCH`, `DELETE`, `OPTIONS` (Next answers `OPTIONS` itself when it isn't exported). Anything else gets `405`.
- `params` is a Promise since 15: always `await` it. `RouteContext<"/path/[param]">` types it from the route.
- `GET` handlers are dynamic (not cached) by default since 15. Opt into caching deliberately, with the project's caching model; with Cache Components on, the `dynamic`, `revalidate` and `runtime` segment exports aren't supported.
- Keep the service layer outside `app/` (`server/orders.ts`), importable by route handlers, server actions and Server Components alike, and mark it `import "server-only"` so it can't be bundled into client code.

## Validation and errors

There's no built-in validation or error mapper; write both once and use them in every handler:

```ts
export function route<C>(fn: (req: NextRequest, ctx: C) => Promise<Response>) {
  return async (req: NextRequest, ctx: C) => {
    try { return await fn(req, ctx); }
    catch (err) { return problemResponse(err); }   // AppError → status; else logged 500
  };
}
export const POST = route(async (req) => {
  const parsed = CreateOrder.safeParse(await req.json().catch(() => undefined));
  if (!parsed.success) throw new ValidationError(parsed.error.issues);
  const order = await createOrder(await requireCaller(), parsed.data);
  return Response.json(order, { status: 201, headers: { Location: `/api/orders/${order.id}` } });
});
```

`req.json()` throws on an empty or malformed body; catch it and return the validation error, not a `500`.

## Auth and CSRF

Route handlers called from the browser with cookies are open to cross-site requests. Check the `Origin` header on state-changing methods against the app's own origin (or use the project's CSRF protection), and keep `SameSite=Lax` or stricter on session cookies. Middleware (renamed Proxy, in `proxy.ts`, in recent Next.js versions; check the installed one) can gate whole paths, but check authorization again in the handler: it is a routing layer, not the only lock.

## OpenAPI

Next generates no spec. For endpoints others call, write the spec first, or generate it from the Zod schemas, and commit it.

## Testing

Route handlers are plain functions over web `Request` and `Response`, so tests can import and call them:

```ts
import { POST } from "@/app/api/orders/route";
const res = await POST(new NextRequest("http://localhost/api/orders", { method: "POST", body: "{}" }), { params: Promise.resolve({}) });
expect(res.status).toBe(422);
```

Mock `next/headers` (cookies, headers) where auth reads them, or move auth into a function the test can replace. Then call the endpoints on `next dev` for step 5.
