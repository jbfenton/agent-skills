# Node services: shared

Applies to every Node framework. Then read the framework's own file. Versions checked on 2026-12-22: Node 26 is the latest LTS (24 and 22 are also in LTS; 20 is end of life), Zod 4, pino 10.

## TypeScript

- Follow the project's setup (`tsc` build, `tsx`, a bundler). Node runs `.ts` files directly by stripping types (on by default since 22.18 and 23.6, stable since 24.12 and 25.2), but only **erasable** syntax: no `enum`, no namespaces with runtime code, no parameter properties, no decorators. Projects relying on stripping set `"erasableSyntaxOnly": true` and `"verbatimModuleSyntax": true` in `tsconfig.json`, use `import type`, and write file extensions in relative imports. NestJS needs decorators, so it always compiles.
- `strict: true`. The request body is `unknown` until a schema has parsed it.

## Validation

Use the project's library; for a new service, Zod 4 (`import * as z from "zod"`), or the framework's native schema (TypeBox or JSON Schema in Fastify). Parse at the boundary with `safeParse` and turn failures into the contract's validation error:

```ts
const CreateOrder = z.strictObject({           // rejects unknown fields; z.object strips them
  customerId: z.string().startsWith("cus_"),
  lines: z.array(z.object({ sku: z.string(), quantity: z.int().min(1) })).min(1).max(100),
});

const parsed = CreateOrder.safeParse(body);
if (!parsed.success) throw new ValidationError(parsed.error.issues);
```

Map each issue's `path` to a JSON Pointer (`/lines/0/quantity`) for the Problem Details `errors` list.

## Config

Read the environment once, at startup, into a typed, validated object, and import that object everywhere else. Fail fast with a clear message when a required setting is missing.

```ts
const Env = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  PORT: z.coerce.number().int().default(3000),
  HOST: z.string().default("localhost"),          // "0.0.0.0" in containers
  DATABASE_URL: z.url(),
});
export const config = Env.parse(process.env);
```

For local development, Node loads `.env` files with `node --env-file=.env` (or `--env-file-if-exists`); no `dotenv` package is needed. Secrets never live in code or committed files.

## Domain errors

```ts
export class AppError extends Error {
  constructor(
    readonly status: number,
    readonly type: string,      // Problem Details type
    readonly title: string,
    readonly detail?: string,
    readonly extra?: Record<string, unknown>,
  ) { super(detail ?? title); }
}
export class NotFound extends AppError {
  constructor(what: string) { super(404, "https://api.example.com/problems/not-found", "Not found", `${what} was not found.`); }
}
```

The framework's error handler turns an `AppError` into `application/problem+json`, and anything else into a logged `500` with a generic body.

## Logging

Structured JSON logs with pino (Fastify has it built in): one line per request with method, route, status, duration and request ID; errors logged with their stack. Use the incoming `X-Request-Id` (or the trace ID) when present, else generate one, and return it in the response. Redact secrets: `redact: ["req.headers.authorization", "req.headers.cookie"]`. Never log request bodies wholesale.

## Outbound calls

`fetch` is built in. Every outbound call gets a timeout (`signal: AbortSignal.timeout(5000)`), and retries only for idempotent requests with backoff. Check `res.ok` before reading the body; `fetch` doesn't throw on `4xx` or `5xx`.

## Shutdown

On `SIGTERM`, stop accepting connections, let in-flight requests finish (with a deadline shorter than the platform's kill timeout), then close database pools and exit. Each framework has a close method; wire it to the signal. Unhandled rejections and uncaught exceptions are logged, then the process exits non-zero so the platform restarts it.

## Testing

Use the project's runner (Vitest, Jest or `node:test`). Tests call the app in process through the framework's helper (Fastify `inject`, Hono `app.request`, supertest for Express and NestJS, or calling a Next.js route handler with a `Request`). Use a real test database (Docker, or the dev setup) for data access; mock only third-party HTTP.
