# Hono

Checked against the docs on 2026-12-22: Hono 5 is current; v4 gets security fixes only, until the end of April 2027. Check the installed major and read the upgrade notes before changing a v4 project's patterns. Hono is built on web standards (`Request`, `Response`), so the same app runs on Node, Bun, Deno, Cloudflare Workers and other edge runtimes; find which one the project deploys to, because bindings, env access and limits differ.

## Shape of an app

```ts
// app.ts
import { Hono } from "hono";
export const app = new Hono<{ Bindings: Env; Variables: { requestId: string } }>()
  .use(requestId())
  .route("/v1/orders", orders)
  .notFound((c) => problem(c, 404, "Not found"))
  .onError(errorHandler);

// server.ts (Node)
import { serve } from "@hono/node-server";
const server = serve({ fetch: app.fetch, port: config.PORT });
process.on("SIGTERM", () => server.close(() => process.exit(0)));
```

On Workers or other edge runtimes, export the app (`export default app`) and read config from `c.env` bindings rather than `process.env`. Chain route definitions (as above) when the project uses Hono's typed RPC client, so the route types flow to the client.

## Validation

`@hono/zod-validator` (or `@hono/standard-validator` for any Standard Schema library) validates a part of the request (`json`, `query`, `param`, `header`, `cookie`, `form`) and types `c.req.valid(...)`:

```ts
import { zValidator } from "@hono/zod-validator";
orders.post("/",
  zValidator("json", CreateOrder, (result, c) => {
    if (!result.success) throw new ValidationError(result.error.issues);
  }),
  async (c) => {
    const order = await createOrder(c.req.valid("json"));
    c.header("Location", `/v1/orders/${order.id}`);
    return c.json(order, 201);
  });
```

Pass the hook (third argument) so failures use the contract's error shape rather than the default response. `json` and `form` validation only read the body when the request's `Content-Type` matches; in tests, set the header or the body validates as `{}`.

## Errors

`app.onError((err, c) => …)` is the error mapper. Hono's `HTTPException` (`hono/http-exception`) carries a status; check `err instanceof HTTPException` and map it, along with your `AppError`s, to Problem Details, and log anything else as a `500`.

## OpenAPI

`@hono/zod-openapi` defines routes with `createRoute` and registers them on an `OpenAPIHono` app with `app.openapi(route, handler)`, so validation, types and the spec share one schema. `app.doc(path, { openapi: "3.1.0", info })` serves it; the docs example uses 3.0.0, so set the version deliberately. Write the generated document to a file and commit it.

## Testing

`app.request()` takes a path or `Request` and returns the `Response`, with optional env bindings as the third argument:

```ts
const res = await app.request("/v1/orders", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({}),
}, testEnv);
expect(res.status).toBe(422);
```
