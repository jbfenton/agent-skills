# Transports, auth and logging

## Which transport

| | stdio | Streamable HTTP |
|---|---|---|
| Runs as | a subprocess the client starts | a web service |
| Clients | one, on the same machine | many, anywhere |
| Credentials | environment variables the client passes | HTTP auth (OAuth for public servers) |
| Use for | local tools, developer machines, desktop clients | shared or hosted servers, team-wide integrations |

HTTP+SSE (the older HTTP transport) is deprecated; don't build new servers on it. Many servers support both stdio and HTTP from one codebase, choosing at startup by flag or environment variable.

## stdio

- **stdout carries only protocol messages.** One stray `console.log` or `print` corrupts the stream and the client disconnects. Log to stderr: `console.error`, Python's `logging` (which writes to stderr by default), or the .NET console logger set to stderr.
- Read credentials from environment variables at startup and fail with a clear stderr message naming any that are missing.
- Document the client config the user adds, with the command, arguments and environment variable names (never values).

## Streamable HTTP

The 2026-07-28 spec made the protocol stateless: no session IDs, and each request carries what the server needs. Servers built with the current SDKs can run behind an ordinary load balancer with no sticky sessions.

TypeScript v2 serves HTTP through a handler created from the server factory, then adapted for the host:

```ts
import { createMcpHandler } from "@modelcontextprotocol/server";
import { toNodeHandler } from "@modelcontextprotocol/node";
const handler = createMcpHandler(() => createServer());
// Plain node:http gets no Host or Origin checks from the SDK: add its localhost validation (below) before serving.
http.createServer(toNodeHandler(handler)).listen(3001, "127.0.0.1");
```

The Express, Fastify and Hono middleware packages mount the same handler in those frameworks. Check the installed SDK's serving docs for the exact helpers.

### Local HTTP servers

A server on a developer machine listening over HTTP is reachable from any web page the user visits, through DNS rebinding. The spec requires validating the `Origin` header on every request (reject with `403`), and local servers bind to `127.0.0.1`, never `0.0.0.0`. The TypeScript SDK doesn't add Host and Origin checks to a plain `node:http` server by itself; use its localhost validation helpers from `@modelcontextprotocol/node`. In ASP.NET Core, set `AllowedHosts` to the real host names rather than `*`, and restrict CORS.

### Auth for remote servers

- Authorization is optional in the spec and applies to HTTP. A stdio server takes credentials from its environment instead.
- A remote server that needs auth is an **OAuth resource server**: it validates the bearer token on every request (signature, expiry, and that the token's audience is this server, so tokens issued for other services are refused), returns `401` with `WWW-Authenticate` when it's missing or invalid, and publishes Protected Resource Metadata (RFC 9728) pointing clients at the authorization server. It doesn't issue tokens itself; use the organisation's identity provider.
- Never pass the client's token through to the upstream API. The server holds its own upstream credentials, or exchanges the token for one issued to it.
- For an internal server behind the organisation's network or gateway, follow how its other internal services authenticate, and say what you chose.

## Logging and limits

- Log each tool call with its name, duration and outcome (not its arguments when they may hold personal data), to stderr or the service's log pipeline.
- Rate-limit outbound calls to the wrapped API, and turn upstream `429`s into a tool error that tells the model to wait or narrow the request.
- Timeouts on every upstream call, shorter than the client's tool-call timeout.
