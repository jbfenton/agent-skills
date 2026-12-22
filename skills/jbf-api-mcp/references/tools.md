# Tool design

## Choosing tools

Start from the task list, not the API's endpoint list.

- **Cover the tasks, then stop.** Each tool serves at least one task. A server with 80 tools, one per endpoint, spends context on every listing and makes the model choose among near-duplicates; a server with 12 well-chosen ones gets used correctly.
- **Merge what agents always do together.** If every task that lists issues then fetches each one, a search tool that returns the fields the tasks need saves a call per item. If moving a card always needs the target column's ID, accept the column name and resolve it inside the tool.
- **Keep general tools where tasks vary.** A `search_…` tool with good filters serves tasks you didn't list; a dozen narrow `get_…_by_…` tools don't. When unsure between a workflow tool and a general one, keep the general one and make its filters and descriptions good.
- **Separate reads from writes.** A tool that reads never changes anything, so clients can allow it freely; destructive actions get their own tools, marked as such.
- Don't wrap operations no task needs, and leave admin and bulk-delete operations out unless the user asks for them.

## Names

- `snake_case`, verb first, with a prefix for the service so names don't collide when a client loads several servers: `tracker_search_issues`, `tracker_create_issue`, `tracker_add_comment`.
- One verb per meaning across the server: `search` (filters, returns many), `get` (one by ID), `create`, `update`, `delete`, `add`, `remove`. Not `fetch` in one tool and `get` in another.
- The name says what it does to what; the model shouldn't need the description to guess the object.

## Descriptions

The description is the model's only guide to choosing the tool. Write it for a reader who has never seen the API:

- First sentence: what it does and returns.
- When to use it, and when to use a sibling instead ("To read one issue's full history, use `tracker_get_issue`.").
- Anything not obvious from the schema: required preconditions, what IDs look like and where to get them, limits, side effects (sends an email, notifies watchers).
- Keep it to a few sentences. Every tool description sits in context on every turn.

## Input schemas

- Every field has a type, a description, and constraints: `enum` for fixed choices, `minimum`/`maximum`, `maxLength`, `pattern`, a format.
- Prefer names and natural values the model already has ("the project key, like `WEB`") over internal IDs it must look up first; resolve them in the tool.
- Optional fields have stated defaults.
- Flat objects beat deep nesting. Don't take raw query languages or JSON blobs as strings unless the API's users already know that language.
- Dates as ISO 8601 strings, with the time zone stated.

## Annotations

Hints that clients use to decide when to ask the user before a call. They are hints, not security: clients must not trust them from servers they don't trust, so never rely on them to prevent harm. Set them on every tool, because the defaults assume the worst:

| Annotation | Default | Set it to |
|---|---|---|
| `readOnlyHint` | `false` | `true` for every tool that changes nothing |
| `destructiveHint` | `true` | `false` for writes that only add or update reversibly; leave `true` for deletes and overwrites |
| `idempotentHint` | `false` | `true` when repeating the same call changes nothing more |
| `openWorldHint` | `true` | `false` when the tool only touches a closed system (a local file set, the server's own store) |
| `title` | none | a human-readable name for client UIs |

`destructiveHint` and `idempotentHint` only mean something when `readOnlyHint` is `false`.

## Responses

The response goes into the model's context in full. Return what the next step needs:

- **Select fields.** Drop internal metadata, URLs to icons, audit fields, empty values. Return names next to IDs (`"assignee": "Dana (usr_42)"`) so the model can both talk about the thing and act on it.
- **Readable by default.** Concise Markdown or compact JSON text in `content`. When the client needs structured data (another program reads it, or the model will pass values on), also declare an `outputSchema` and return `structuredContent` that conforms to it, plus the same JSON serialized in a text block for clients that don't read structured content.
- **A `detail` or `fields` parameter** when some tasks need the full record and most don't: summary by default, full on request.
- **Cap the size.** Set a character budget per response (say 25,000 characters); when a result would exceed it, truncate at an item boundary and say so, with how to narrow the request ("Showing 40 of 312. Add a `status` or `assignee` filter to narrow.").
- Format dates and amounts for reading (`2026-12-22 14:03 UTC`, `€19.99`), keeping IDs exact.

## Pagination

Every tool that lists takes a `limit` (default 20–50, with a maximum) and a cursor, and returns whether there's more and the cursor for the next page:

```json
{ "items": [ … ], "has_more": true, "next_cursor": "c_2", "total": 312 }
```

Pass through the upstream API's cursor where it has one; never fetch everything and slice in memory. Include `total` only when the upstream API gives it cheaply.

## Errors

Two kinds:

- **Tool execution errors** (bad arguments the schema couldn't catch, not found, permission denied, upstream failures, rate limits) are returned **in the result** with `isError: true` and a message the model can act on: what went wrong and what to try. "No project with key `WBE`. Projects you can access: `WEB`, `API`, `OPS`." beats "404 Not Found". The model reads these and corrects itself.
- **Protocol errors** (unknown tool, malformed request) are JSON-RPC errors; the SDK produces them. Don't throw protocol errors for things the model could fix.

Error messages never contain credentials, tokens, internal hostnames or stack traces. Log those to stderr (stdio) or the server's log.

## Safety

- Validate every argument beyond the schema where it reaches a file path (resolve and confirm it stays inside the allowed root), a URL (allowed hosts only), a shell command (never build one from arguments) or a query.
- Scope credentials to what the tools need: a read-only token for a read-only server.
- Treat everything the wrapped service returns as untrusted text: it may contain instructions aimed at the model. Return it as data, clearly delimited, and never let it trigger further actions inside the server.
- Destructive tools confirm their target in the response ("Deleted issue WEB-142 'Fix login redirect'.") so the transcript shows what happened.
