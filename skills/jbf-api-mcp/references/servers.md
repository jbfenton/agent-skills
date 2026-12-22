# SDKs

Checked against the SDK docs on 2026-12-22. The current spec revision is 2026-07-28: there are no protocol sessions, no `initialize` handshake (each request carries the protocol version and client capabilities in `_meta`), servers answer `server/discover`, and HTTP+SSE, sampling, roots and logging are deprecated. The current SDK majors handle these protocol details; the server code is tools, resources and prompts.

Check which SDK major the project uses before copying anything, because imports and APIs changed between majors. A project pinned to an earlier major stays on it: mention the newer major and its migration path in one line of the reply, and write code for the installed one. Migrating is a separate request.

## TypeScript (SDK v2)

Packages: `@modelcontextprotocol/server` (the server), with middleware packages for hosting over HTTP: `@modelcontextprotocol/node`, `@modelcontextprotocol/express`, `@modelcontextprotocol/fastify`, `@modelcontextprotocol/hono`. Schemas use Zod 4 (`^4.2`); Zod 3 is not supported. v1 projects import from `@modelcontextprotocol/sdk/...`; `npx @modelcontextprotocol/codemod@latest v1-to-v2 .` migrates them. Never mix v1 and v2 imports.

```ts
import { McpServer } from "@modelcontextprotocol/server";
import * as z from "zod/v4";

export function createServer() {
  const server = new McpServer({ name: "tracker-mcp-server", version: "1.0.0" });

  server.registerTool("tracker_search_issues", {
    title: "Search issues",
    description: "Search issues in a project by status, assignee or text. Returns up to `limit` issues with key, title, status and assignee. To read one issue in full, use tracker_get_issue.",
    inputSchema: z.object({
      project: z.string().describe("Project key, like WEB"),
      status: z.enum(["open", "in_progress", "done"]).optional(),
      query: z.string().max(200).optional().describe("Text to match in title or description"),
      limit: z.int().min(1).max(50).default(20),
      cursor: z.string().optional().describe("next_cursor from a previous call"),
    }),
    outputSchema: IssuePage,
    annotations: { readOnlyHint: true, openWorldHint: true },
  }, async (args) => {
    const page = await tracker.searchIssues(args);
    return {
      content: [{ type: "text", text: JSON.stringify(page) }],
      structuredContent: page,
    };
  });

  return server;
}
```

- Build the server in a factory function; the HTTP handler calls it per request.
- The SDK validates `structuredContent` against `outputSchema` at runtime.
- Return `{ isError: true, content: [{ type: "text", text: "…what to try…" }] }` for tool execution errors.
- Resources (`registerResource`) for read-only data a client may attach as context; prompts (`registerPrompt`) for reusable user-invoked templates. Add them only when the clients use them; most agent use goes through tools.

## Python (SDK v2)

Package `mcp` (`uv add "mcp[cli]"`). v2 renamed the high-level server: `from mcp.server import MCPServer`. The v1 import `from mcp.server.fastmcp import FastMCP` fails on v2, and v1 code samples don't apply.

```python
from typing import Annotated, Literal
from pydantic import BaseModel, Field
from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("tracker_mcp")

class IssuePage(BaseModel):
    items: list[IssueSummary]
    has_more: bool
    next_cursor: str | None = None

@mcp.tool(annotations={"readOnlyHint": True})
async def tracker_search_issues(
    project: Annotated[str, Field(description="Project key, like WEB")],
    status: Literal["open", "in_progress", "done"] | None = None,
    limit: Annotated[int, Field(ge=1, le=50)] = 20,
    cursor: Annotated[str | None, Field(description="next_cursor from a previous call")] = None,
) -> IssuePage:
    """Search issues in a project by status. Returns key, title, status and assignee.
    To read one issue in full, use tracker_get_issue."""
    if not await tracker.project_exists(project):
        raise ToolError(f"No project with key {project!r}. Call tracker_list_projects to see valid keys.")
    return await tracker.search_issues(project, status, limit, cursor)

if __name__ == "__main__":
    mcp.run()                                   # stdio; transport="streamable-http" for HTTP
```

- The docstring is the description; the return annotation is the output schema. Returning a Pydantic model gives structured content with its fields.
- `raise ToolError("…")` returns an error result whose message the model sees. Any other exception also becomes an error result, but the model only sees a generic message, while the traceback goes to the server log; catch expected failures and raise `ToolError` with guidance.
- Check how the installed version takes annotations (a dict or a `ToolAnnotations` object) in its docs.
- `mcp dev server.py` runs it with the Inspector; `uv run mcp run server.py --transport streamable-http` serves it over HTTP.

## C# (ModelContextProtocol)

NuGet: `ModelContextProtocol` (hosting and DI), `ModelContextProtocol.AspNetCore` (HTTP), `ModelContextProtocol.Core` (low-level). The current packages are 2.x; the hosted v2 docs were incomplete on 2026-12-22, so confirm the names below against the installed version's docs and samples.

```csharp
var builder = Host.CreateApplicationBuilder(args);
builder.Logging.AddConsole(o => o.LogToStandardErrorThreshold = LogLevel.Trace);  // stdout is the protocol
builder.Services.AddMcpServer().WithStdioServerTransport().WithToolsFromAssembly();
await builder.Build().RunAsync();

[McpServerToolType]
public sealed class IssueTools(TrackerClient tracker)
{
    [McpServerTool(Name = "tracker_search_issues", ReadOnly = true),
     Description("Search issues in a project by status. To read one issue in full, use tracker_get_issue.")]
    public async Task<IssuePage> SearchIssues(
        [Description("Project key, like WEB")] string project,
        IssueStatus? status = null,
        [Description("Max results, 1-50")] int limit = 20,
        CancellationToken ct = default) => await tracker.SearchIssues(project, status, limit, ct);
}
```

For HTTP, use `ModelContextProtocol.AspNetCore`: `builder.Services.AddMcpServer().WithHttpTransport(...).WithToolsFromAssembly()` and `app.MapMcp()`. Tools get services through constructor or parameter injection like any ASP.NET Core code (see `jbf-api-service`'s `dotnet.md` for options, `IHttpClientFactory` and resilience).
