---
name: jbf-api-mcp
description: Builds MCP servers that agents can use well, by choosing tools from the tasks an agent will attempt, writing names, descriptions and schemas for a model reader, keeping responses small and paginated, returning errors that say what to try next, and proving it with the MCP Inspector and a task evaluation run by a fresh subagent. Covers the TypeScript, Python and C# SDKs over stdio or Streamable HTTP. Use when building or changing an MCP server or its tools, wrapping an API for agents, or when agents pick the wrong tool, misuse one or run out of context with it.
---

# MCP server

An MCP server's user is a **model**. It picks a tool from names and descriptions alone, fills in arguments from the schema, and reads every byte the tool returns into a limited context. So the work is mostly **tool design**: few tools, each matched to a task an agent will attempt, described so the model can tell when to use it, returning only what the next step needs. The server is good when an agent with nothing but its tools can finish real tasks.

**The project wins.** Use its language, SDK and version, layout and existing tool conventions. MCP and its SDKs change fast (the 2026-07-28 spec removed sessions and the initialize handshake; the TypeScript and Python SDKs both have new majors), so facts come from the installed SDK's docs; detect its version before writing code.

## 1. Find what's already true

Read the project and any existing server, and list:

- the language, the MCP SDK package and version, and which spec revision that SDK implements
- the service it wraps: its API docs, auth method, rate limits, and which operations write or delete
- where it runs: locally as a subprocess of the client (stdio), or remotely for many clients (Streamable HTTP)
- who connects: which clients, and what they support (structured output, annotations, resources, prompts)
- existing tools, if any: names, descriptions, and complaints ("the agent keeps calling X when it should call Y")

Then classify the request:

- **New server:** steps 2–5.
- **New or changed tools:** steps 2–5 for those tools, keeping the server's naming and response conventions.
- **Review:** run the review list in `references/checks.md` against the server and report each finding as `<file>:<line> problem → fix`.

This step is done when the SDK and version, the wrapped service and the transport are listed.

## 2. List the tasks

Write 5–10 tasks an agent will attempt with the server, in the user's words ("find the open invoices for a customer and say which are overdue", "move a card to Done and comment on it"). Then choose the tools that serve them, following `references/tools.md`. Show the user the task list and the tool list together before building.

## 3. Write each tool

For each tool, following `references/tools.md`: the name, the description, the input schema with constraints and described fields, the annotations, the response shape (and output schema where useful), pagination, and the errors it returns.

## 4. Build

Follow `references/servers.md` for the project's SDK and `references/transports.md` for the transport, auth and logging. Credentials come from the environment (stdio) or the transport's auth (HTTP), never from tool arguments or code.

## 5. Check

Follow `references/checks.md`:

1. Build or compile, and list and call every tool through the MCP Inspector's CLI mode.
2. Write the task questions with verified answers, then have a fresh subagent attempt them using only the server.
3. Fix what the run shows (wrong tool picks, bad arguments, too much output, confusing errors) and run it again.

Calls against the wrapped service use read-only operations or a test account, and only after asking; never run a destructive tool against real data. Stop when the checks pass, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, the SDK and version, the spec revision and the transport
- the task list, and the tools with their annotations
- the Inspector results: every tool listed and called, with what each returned
- the evaluation: each question, whether the subagent answered it correctly, the tool calls it made, and what was changed after the run
- anything not verified, and why

A server that compiles but that no agent has used to finish a task isn't finished.
