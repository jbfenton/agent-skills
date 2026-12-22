# ASP.NET Core

Checked against the docs on 2026-12-22: .NET 10 is the LTS (supported to November 2028) and .NET 11 the current STS release; .NET 8 and 9 are out of support. Check `TargetFramework` in the `.csproj`, and read the version notes when a feature below is marked with a version.

## Minimal APIs or controllers

Follow the project. For new services, minimal APIs grouped by feature are the lighter default; controllers suit projects that already use them or need their filters and conventions.

```csharp
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddProblemDetails();
builder.Services.AddValidation();                    // minimal API validation, .NET 10+
builder.Services.AddOpenApi();
builder.Services.AddOptions<PaymentsOptions>()
    .BindConfiguration("Payments").ValidateDataAnnotations().ValidateOnStart();
builder.Services.AddScoped<OrderService>();
builder.Services.AddHealthChecks().AddDbContextCheck<AppDbContext>();

var app = builder.Build();
app.UseExceptionHandler();
app.UseStatusCodePages();
app.MapOpenApi();
app.MapHealthChecks("/livez", new() { Predicate = _ => false });   // process up; checks nothing external
app.MapHealthChecks("/readyz");                                     // runs the database check
app.MapGroup("/v1/orders").MapOrders().WithTags("orders");
app.Run();

public partial class Program;   // lets tests reference Program; newer templates may already make it public
```

```csharp
public static class OrderEndpoints
{
    public static RouteGroupBuilder MapOrders(this RouteGroupBuilder g)
    {
        g.MapPost("/", async Task<Results<Created<OrderDto>, ValidationProblem, Conflict<ProblemDetails>>>
            (CreateOrder body, OrderService svc, CancellationToken ct) =>
        {
            var order = await svc.Create(body, ct);
            return TypedResults.Created($"/v1/orders/{order.Id}", order);
        });
        return g;
    }
}
```

`TypedResults` with a `Results<…>` return type puts every status in the generated spec and makes handlers testable without a server.

## Dependency injection

- **Lifetimes:** `AddScoped` for anything per request (the `DbContext`, services using it), `AddSingleton` for stateless or thread-safe shared things, `AddTransient` for cheap stateless helpers. A singleton must never depend on a scoped service; the default host catches this at startup in Development.
- Constructor or parameter injection only; no service locator calls.
- **Options:** bind config sections to classes with `AddOptions<T>().BindConfiguration(...)`, validate with `ValidateDataAnnotations()` and `ValidateOnStart()` so bad config fails at startup, and inject `IOptions<T>`. Secrets come from user secrets locally and the platform's secret store in production, never `appsettings.json`.

## Async

`async` all the way: never `.Result`, `.Wait()` or `GetAwaiter().GetResult()` on the request path. Take a `CancellationToken` in every endpoint and pass it to EF Core, `HttpClient` and anything else that accepts one. No `async void`.

## Validation

- In .NET 10 and later, `AddValidation()` validates minimal API parameters (records and classes with DataAnnotations attributes) and returns a `400` validation problem. Controllers with `[ApiController]` do this automatically.
- Projects using FluentValidation follow their existing pattern.
- If the contract uses `422`, or Problem Details with JSON Pointers, customise the response in one place rather than per endpoint.

## Errors

`AddProblemDetails()` with `UseExceptionHandler()` and `UseStatusCodePages()` turns unhandled exceptions and bare status codes into Problem Details. Map domain exceptions to statuses in an `IExceptionHandler` registered with `AddExceptionHandler<T>()`. The default response never includes exception details outside Development; keep it that way. A unique-constraint `DbUpdateException` is translated to a `409` in the service.

## Outbound HTTP

Use `IHttpClientFactory` through typed clients (`AddHttpClient<PaymentsClient>()`), never `new HttpClient()` per call. Add `AddStandardResilienceHandler()` from `Microsoft.Extensions.Http.Resilience` for timeouts, retries with jitter and a circuit breaker; it retries all methods by default, so call `options.Retry.DisableForUnsafeHttpMethods()` unless the upstream calls are idempotent.

## Data access

EF Core through a scoped `DbContext`: `AsNoTracking()` for reads, projections with `Select` into DTOs rather than returning entities, `ExecuteUpdateAsync` and `ExecuteDeleteAsync` for bulk changes. Migrations and query performance belong to `jbf-db-schema` and `jbf-db-performance`.

## OpenAPI

`Microsoft.AspNetCore.OpenApi` (`AddOpenApi`, `MapOpenApi`) generates the document, OpenAPI 3.1 by default in .NET 10. Generate it at build time with the `Microsoft.Extensions.ApiDescription.Server` package and `<OpenApiGenerateDocumentsOnBuild>true</OpenApiGenerateDocumentsOnBuild>` (plus `<OpenApiDocumentsDirectory>` for the output folder), and commit the file. Templates map the endpoint only in Development; keep it that way unless the API is public.

## Testing

`WebApplicationFactory<Program>` from `Microsoft.AspNetCore.Mvc.Testing` hosts the app in memory:

```csharp
public class OrderTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task Create_rejects_empty_lines()
    {
        var client = factory.CreateClient();
        var res = await client.PostAsJsonAsync("/v1/orders", new { customerId = "cus_1", lines = Array.Empty<object>() });
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
        Assert.Equal("application/problem+json", res.Content.Headers.ContentType?.MediaType);
    }
}
```

Override services with `factory.WithWebHostBuilder(b => b.ConfigureTestServices(s => …))`. Use a real database in a container (Testcontainers) for data access tests; the EF Core in-memory provider doesn't behave like a relational database.
