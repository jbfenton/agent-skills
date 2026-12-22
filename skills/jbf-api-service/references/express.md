# Express

Checked against the docs on 2026-12-22: Express 5 (needs Node 18+). Check the installed major: much existing code is still on 4, and the two differ in ways that matter below.

## What changed in 5

- **Async errors:** a rejected promise or a throw inside an async handler or middleware goes to the error middleware, as if `next(err)` were called. On Express 4 it doesn't: the request hangs or the process logs an unhandled rejection, so 4 needs a wrapper (`(fn) => (req, res, next) => fn(req, res, next).catch(next)`) or an upgrade.
- **Path syntax:** wildcards must be named (`/*splat`, or `/{*splat}` to also match the root), optional segments use braces (`/:file{.:ext}`), and the old `?` suffix is gone.
- `req.query` is a read-only getter; `express.urlencoded` defaults to `extended: false`; `res.json(obj, status)` and `app.del` are removed. Use `res.status(201).json(obj)`.

## Shape of an app

```ts
// app.ts
export function buildApp() {
  const app = express();
  app.disable("x-powered-by");
  app.use(requestId);                       // sets req.id, echoes X-Request-Id
  app.use(express.json({ limit: "100kb" }));
  app.use("/v1/orders", ordersRouter);
  app.use(notFound);                        // after all routes
  app.use(errorHandler);                    // last, with four arguments
  return app;
}
// server.ts
const server = buildApp().listen(config.PORT);
process.on("SIGTERM", () => server.close(() => process.exit(0)));
```

**Middleware order is behaviour:** body parsing before routes, auth before the routes it protects, the 404 handler after every route, the error handler last. Express recognises error middleware by its four parameters, so keep all four even when one is unused.

## Validation

Express has none built in. Validate in a small middleware per route with the project's library:

```ts
const validate = (schema: z.ZodType) => (req: Request, res: Response, next: NextFunction) => {
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return next(new ValidationError(parsed.error.issues));
  res.locals.body = parsed.data;            // req.body stays the raw input
  next();
};
router.post("/", validate(CreateOrder), async (req, res) => {
  const order = await createOrder(res.locals.body);
  res.status(201).location(`/v1/orders/${order.id}`).json(order);
});
```

Validate `req.query` and `req.params` the same way; in Express 5, read the parsed values from your own variable rather than writing back to `req.query`.

## Errors

```ts
export const errorHandler: ErrorRequestHandler = (err, req, res, next) => {
  if (res.headersSent) return next(err);
  const p = toProblem(err, req.id);         // AppError → its status; else 500, logged
  res.status(p.status).type("application/problem+json").json(p);
};
```

## Security basics

`helmet` for headers, `cors` configured with an explicit origin list (never `*` with credentials), and a rate limiter on auth and expensive routes. Behind a proxy, set `app.set("trust proxy", …)` to the proxy's hop count or address, so `req.ip` and HTTPS detection are right.

## OpenAPI

Express doesn't generate a spec. Write the spec first and validate requests against it (`express-openapi-validator`), or generate it from the Zod schemas (`@asteasolutions/zod-to-openapi`). Follow the project.

## Testing

supertest drives the app without listening on a port:

```ts
const res = await request(buildApp()).post("/v1/orders").send({}).expect(422);
expect(res.type).toBe("application/problem+json");
```
