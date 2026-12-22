# Fastify

Checked against the docs on 2026-12-22: Fastify 5 (needs Node 20+). Fastify 5 requires full JSON Schemas (with `type`) for `querystring`, `params`, `body` and `response`.

## Shape of an app

Build the app in a function, so tests can create a fresh instance, and start it in a separate entry file.

```ts
// app.ts
import Fastify from "fastify";
export async function buildApp(opts = {}) {
  const app = Fastify({ logger: true, ...opts });
  await app.register(import("./plugins/db.js"));
  await app.register(import("./orders/routes.js"), { prefix: "/v1/orders" });
  app.setErrorHandler(errorHandler);
  return app;
}

// server.ts
const app = await buildApp();
await app.listen({ port: config.PORT, host: config.HOST });   // "0.0.0.0" in containers, "localhost" otherwise
for (const s of ["SIGTERM", "SIGINT"]) process.on(s, () => app.close().then(() => process.exit(0)));
```

- **Plugins and encapsulation:** each `register` creates a child context. Decorators, hooks and plugins added inside it apply only to its routes. Wrap shared infrastructure (the database pool, auth) with `fastify-plugin` so it's visible to the whole app; leave feature routes encapsulated.
- Shared clients go on the instance with `app.decorate("db", pool)`, and close in an `onClose` hook so `app.close()` cleans them up.
- Fastify listens on localhost by default. Containers need `0.0.0.0` to accept traffic; take the host from config so a dev machine doesn't expose the server to its network.

## Validation and serialization

Every route declares a `schema`. Fastify validates `body`, `querystring`, `params` and `headers` against it, and serializes responses through the `response` schema keyed by status, which is faster and drops fields not in the schema (so internal fields can't leak).

Use a type provider so the schema also types the handler: `@fastify/type-provider-typebox`, `@fastify/type-provider-zod`, or `@fastify/type-provider-json-schema-to-ts`. With Zod, set the compilers once:

```ts
import { serializerCompiler, validatorCompiler, type ZodTypeProvider } from "@fastify/type-provider-zod";
app.setValidatorCompiler(validatorCompiler);
app.setSerializerCompiler(serializerCompiler);

app.withTypeProvider<ZodTypeProvider>().post("/", {
  schema: { body: CreateOrder, response: { 201: Order } },
}, async (req, reply) => {
  const order = await createOrder(req.server.db, req.body);   // req.body is typed
  return reply.code(201).header("location", `/v1/orders/${order.id}`).send(order);
});
```

## Errors

`app.setErrorHandler((error, request, reply) => …)` is the one error mapper. Fastify's own validation failures arrive there with `error.validation` set; map them to the contract's validation error. Map `AppError` to its status, and everything else to a logged `500`. `app.setNotFoundHandler` returns the contract's `404` body for unknown routes.

Async handlers can `return` the payload or `throw`; don't also call `reply.send` in the same path.

## OpenAPI

`@fastify/swagger` generates the spec from route schemas; register it before the routes. Set `openapi: { openapi: "3.1.0", info: … }`, because the plugin defaults to 3.0.3. Write the spec to a file in a script or test (`app.swagger()` after `app.ready()`) and commit it.

## Testing

`app.inject()` sends a request through the whole stack without a socket:

```ts
const app = await buildApp({ logger: false });
const res = await app.inject({ method: "POST", url: "/v1/orders", payload: { customerId: "x" } });
expect(res.statusCode).toBe(422);
expect(res.headers["content-type"]).toContain("application/problem+json");
await app.close();
```
