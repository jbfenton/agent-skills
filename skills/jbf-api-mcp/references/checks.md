# Checks

## 1. Build and inspect

Build or compile the server (`npm run build`, `python -m compileall`, `dotnet build`), then drive it with the MCP Inspector's CLI mode, which starts the server, sends one request and prints the result:

```sh
npx @modelcontextprotocol/inspector --cli node build/index.js --method tools/list
npx @modelcontextprotocol/inspector --cli node build/index.js --method tools/call \
  --tool-name tracker_search_issues --tool-arg project=WEB --tool-arg limit=5
```

Use the server's own start command in place of `node build/index.js` (`uv run server.py`, `dotnet run --project src/Server`); for an HTTP server, start it and pass its URL. `--format json` gives output to pipe through `jq`. The CLI exits `0` on success, `5` when the tool returned `isError`, and `14` when a stdio server never came up (usually a crash, or stray output on stdout). Running `npx @modelcontextprotocol/inspector` without `--cli` opens the interactive web UI, for the user to explore.

For every tool:

- it appears in `tools/list` with its description, input schema, annotations and output schema
- a valid call returns the expected shape, within the size budget
- a call with a bad argument (an unknown project, an out-of-range limit) returns `isError` with a message that says what to do
- a listing call returns `next_cursor`, and calling again with it returns the next page

Use read-only tools freely; call write tools only against a test account or sandbox, after asking.

## 2. Task evaluation

The real test: can an agent that knows nothing but the server's tools finish the tasks?

**Write the questions.** From the task list in step 2, write 8–10 questions, saved with the server (for example `evals/tasks.md`) so they can be re-run after changes. Each question:

- needs several tool calls to answer (search, then fetch, then compare), not one
- is read-only, so running it changes nothing
- has one answer that can be checked exactly: a key, a name, a number, a date
- has an answer that won't change: about closed or historical items in a test account, not "the newest issue"
- reads like a real request, without naming the tools to use

Find each answer yourself first, with the Inspector CLI, and record it with the tool calls that led there. A question you can't answer with the tools reveals a missing tool or field: fix that first.

**Run them.** Start a fresh subagent that has not seen the server's code. Give it the Inspector CLI commands for `tools/list` and `tools/call` with this server, and the questions without answers. Tell it to answer using only those commands, not to read the source, and to report for each question its answer, the tool calls it made, and anything that confused it. If the user prefers to connect the server to their client and run the questions there, ask before changing any client config.

**Score and fix.** Compare answers with the recorded ones. For each miss, read the subagent's tool calls and name the cause:

| What it did | Usual fix |
|---|---|
| picked the wrong tool | sharpen both descriptions; say when to use each |
| sent wrong or missing arguments | describe the field with an example; accept a name instead of an ID |
| made many calls for one answer | merge the steps into one tool, or add a filter |
| ran out of context or truncated | return fewer fields by default; lower the default limit |
| gave up after an error | make the error message say what to try next |

Fix, rebuild, and run the questions again with a new subagent. Report both runs.

## Review list

For the Review branch, and as a last pass on your own work.

- **Tools:** each serves a listed task; no near-duplicates; reads and writes are separate tools.
- **Names:** `snake_case`, verb first, service prefix, one verb per meaning.
- **Descriptions:** say what the tool returns, when to use it versus its siblings, and any side effects.
- **Schemas:** every field typed, described and constrained; defaults stated; natural values accepted where the model has them.
- **Annotations:** set on every tool; read-only tools say so; deletes and overwrites keep `destructiveHint`.
- **Responses:** only the fields tasks need; names beside IDs; a size cap with a truncation message; structured content matches the output schema.
- **Lists:** `limit` with a maximum, a cursor, `has_more`.
- **Errors:** execution errors in the result with `isError` and guidance; no credentials, internals or stack traces in messages.
- **Transport:** stdio servers write nothing but protocol to stdout; local HTTP servers bind to `127.0.0.1` and check `Origin`; remote servers validate token audience.
- **Safety:** paths, URLs and commands built from arguments are checked; credentials come from the environment or the transport, scoped to what the tools need; upstream content is treated as data.
