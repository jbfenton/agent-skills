# FastAPI

Checked against the docs on 2026-12-22: FastAPI is still on 0.x releases (0.168 that day), so minor versions can change behaviour; read the release notes when upgrading. Pydantic v2 is required (v1 support is gone), settings come from `pydantic-settings`, and the generated spec is OpenAPI 3.1.

## Shape of an app

```
app/
├── main.py           # create_app(), lifespan, routers, exception handlers
├── config.py         # Settings
├── db.py             # engine, session dependency
├── deps.py           # shared dependencies: current user, pagination
└── orders/
    ├── router.py     # APIRouter: thin endpoints
    ├── schemas.py    # Pydantic request and response models
    ├── service.py    # rules
    └── models.py     # ORM models
```

```python
@asynccontextmanager
async def lifespan(app: FastAPI):
    engine = create_async_engine(settings.database_url)
    app.state.sessionmaker = async_sessionmaker(engine, expire_on_commit=False)
    yield
    await engine.dispose()

def create_app() -> FastAPI:
    app = FastAPI(title="Orders API", version="1.4.0", lifespan=lifespan)
    app.include_router(orders_router, prefix="/v1/orders", tags=["orders"])
    app.add_exception_handler(AppError, app_error_handler)
    app.add_exception_handler(RequestValidationError, validation_error_handler)
    return app
```

Startup and shutdown go in `lifespan`; `@app.on_event` is deprecated. Run locally with `fastapi dev` (reloads) and in production with `fastapi run` or the project's server command; both come with `fastapi[standard]`.

## Dependencies

Use `Annotated` aliases, as the docs recommend, so signatures stay short and reusable:

```python
async def get_session(request: Request) -> AsyncIterator[AsyncSession]:
    async with request.app.state.sessionmaker() as session:
        yield session

Session = Annotated[AsyncSession, Depends(get_session)]
CurrentUser = Annotated[User, Depends(current_user)]

@router.post("/", status_code=201, response_model=OrderOut)
async def create_order(body: OrderCreate, session: Session, user: CurrentUser, response: Response):
    order = await service.create_order(session, user, body)
    response.headers["Location"] = f"/v1/orders/{order.id}"
    return order
```

Dependencies are resolved per request and cached within it, so `get_session` runs once even if several dependencies use it.

## Models

- Separate request and response models (`OrderCreate`, `OrderUpdate`, `OrderOut`); never return ORM objects without a `response_model` (or return annotation), because the response model is what filters out internal fields.
- `model_config = ConfigDict(extra="forbid")` on request models when the contract rejects unknown fields; `from_attributes=True` on response models built from ORM objects.
- Constraints in the type: `Annotated[int, Field(ge=1, le=100)]`, `EmailStr`, `Literal["open", "closed"]`.
- For a `PATCH`, `body.model_dump(exclude_unset=True)` gives only the fields the client sent.

## Async and sync

- `async def` endpoints run on the event loop: everything they call must be async (an async driver like `asyncpg` with SQLAlchemy's async engine, `httpx.AsyncClient`). One sync database call or `requests.get` inside blocks every other request.
- Plain `def` endpoints run in a thread pool, which is the right choice when the project's ORM or client libraries are sync.
- Don't mix within one endpoint. CPU-heavy work goes to a background job; `BackgroundTasks` is only for small fire-and-forget work after the response.

## Errors

- FastAPI returns `422` with its own body for validation failures. To match a Problem Details contract, handle `RequestValidationError` and convert `exc.errors()` (each with a `loc` path) into the `errors` list.
- Raise domain errors (`AppError` subclasses) from services and map them in one handler. Register the HTTP-exception handler on Starlette's `HTTPException`, which also catches the framework's own `404` and `405`.
- A catch-all handler for `Exception` logs and returns a generic `500` body.

## Settings

```python
class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")
    database_url: PostgresDsn
    debug: bool = False

settings = Settings()   # fails at import when a required value is missing
```

## OpenAPI

FastAPI serves the generated spec at `/openapi.json`. Commit it: write `app.openapi()` to `openapi.json` in a small CLI command or test, and fail CI when it differs. Give every route a stable `operation_id` (or a `generate_unique_id_function` on the app) because generated clients use it for method names. Declare error responses with `responses={404: {"model": Problem}}` so they appear in the spec.

## Testing

`TestClient` (sync) or `httpx.AsyncClient(transport=ASGITransport(app=app))` (async tests) call the app in process. Replace dependencies with `app.dependency_overrides[get_session] = override` and clear them after each test. Use `with TestClient(app) as client:` so lifespan runs. Test against the same database engine as production (a Docker PostgreSQL), not SQLite, when the code uses engine-specific SQL.

```python
def test_create_order_rejects_empty_lines(client):
    res = client.post("/v1/orders/", json={"customer_id": "cus_1", "lines": []})
    assert res.status_code == 422
    assert res.headers["content-type"].startswith("application/problem+json")
```
