# Request and response shapes

## Bodies

- **One casing** for every field in the API: the project's, else `camelCase` for JSON consumed by JavaScript clients, `snake_case` where the ecosystem is Python-first. Never mixed.
- **Return the resource** after create and update, so clients don't need a second read.
- **Dates and times** as RFC 3339 strings in UTC with the `Z` (`2026-12-22T14:03:00Z`); dates without a time as `2026-12-22`. Never epoch numbers in one place and strings in another.
- **Money** as an integer in minor units with a currency (`{"amount": 1999, "currency": "EUR"}`), or a decimal string; never a float.
- **Enums** as lowercase strings. Document that clients must tolerate values they don't know, so adding a value later isn't breaking for well-behaved clients (see `evolution.md`).
- **Nullable versus absent:** decide what each means. A common rule: absent in a `PATCH` means "leave it", `null` means "clear it"; in responses, include every field and use `null` for no value.
- **Wrap collections** in an object (`{"data": [...], "next": "…"}`), never a bare array, so pagination and metadata can be added later.
- Request bodies reject unknown fields, or ignore them; pick one and document it. Rejecting catches client typos; ignoring lets older servers accept newer clients.

## Errors: Problem Details

Use RFC 9457 Problem Details (it replaced RFC 7807), with `Content-Type: application/problem+json`, unless the project already has an error shape. Members:

- `type`: a URI naming the error class; it may be a docs page about that error. Defaults to `about:blank`, meaning "nothing beyond the status".
- `title`: a short, fixed summary of the class. Same for every occurrence.
- `status`: the HTTP status, repeated for convenience.
- `detail`: this occurrence, in words a client developer can act on.
- `instance`: a URI for this occurrence, often a request ID path.

Add extension members for what clients need to act on. For validation, a list of field errors:

```json
{
  "type": "https://api.example.com/problems/validation",
  "title": "Request is invalid",
  "status": 422,
  "detail": "2 fields failed validation.",
  "errors": [
    { "pointer": "/email", "detail": "must be a valid email address" },
    { "pointer": "/items/0/quantity", "detail": "must be at least 1" }
  ]
}
```

- Field locations as JSON Pointers into the request body (`/items/0/quantity`), or the parameter name for query and path params.
- A stable machine-readable `type` per error class lets clients branch without parsing English.
- Errors never carry stack traces, SQL, internal hostnames or library messages. Log those server-side under the request ID and return the ID.

## Pagination

Every collection is paginated from day one, with a default and a maximum page size (say 20 and 100). Adding pagination later is breaking.

- **Cursor** (the default for anything large or changing): the response carries an opaque `next` cursor; the client sends it back as `?cursor=…`. The server encodes the last row's sort key and ID in it, which gives keyset queries that stay fast and don't skip or repeat rows when data changes. Cursors are opaque to clients: base64 the key, and validate it on the way in.
- **Offset** (`?offset=40&limit=20`, or `page`): fine for small, stable collections and for UIs that need page numbers. It slows as offsets grow and shifts when rows are inserted.
- Return a total count only when clients need it; counting large tables is expensive. `hasMore` or a null `next` is usually enough.
- A `Link` header with `rel="next"` is an alternative to `next` in the body. Pick one per API.

```json
{ "data": [ … ], "next": "eyJjIjoiMjAyNi0xMi0yMlQxNDowMzowMFoiLCJpIjoiOGY0In0" }
```

## Filtering, sorting, fields

- Filters are query params named after fields: `?status=open&customerId=cus_123`. Ranges with suffixes or brackets, following the project: `createdAfter=…`, `created[gte]=…`.
- Sorting: `?sort=-createdAt,name` (minus for descending) is a common form. Allow only sort fields that have an index behind them, and always add a unique tiebreaker (the ID) on the server.
- Sparse fields (`?fields=id,name`) and embedding (`?expand=customer`) only when clients ask; each adds combinations to test.
- Search across many fields is its own param (`?q=`) with documented behaviour.

## Idempotency keys

Any `POST` that creates something or moves money accepts an `Idempotency-Key` header (an IETF draft, widely used). The client sends a unique key per logical operation; on retry it sends the same key.

The server:

1. Stores the key with a fingerprint of the request body and the response, scoped to the caller, for a stated window (24 hours is common).
2. On a repeat with the same body, returns the stored response without running the operation again.
3. On a repeat with a different body, returns `422` (or `409`): the key was reused for a different request.
4. While the first request is still running, returns `409` to the repeat.

Document which operations accept or require it.

## Concurrency

When two clients can edit the same resource, return an `ETag` with it and accept `If-Match` on `PUT`, `PATCH` and `DELETE`. A stale `If-Match` gets `412`; the client reloads and retries. Without this, the last write silently wins.

## Rate limits

Return `429` with `Retry-After` (seconds, or an HTTP date) when a client is over its limit. To tell clients where they stand before they hit it, the IETF `RateLimit-Policy` and `RateLimit` fields are still a draft; many APIs send the older `X-RateLimit-Limit`, `-Remaining` and `-Reset`. Match the project, and document which.

## Caching

- `GET` responses state their cacheability: `Cache-Control: no-store` for anything private or personal, `private, max-age=…` for per-user data clients may reuse, `public, max-age=…` only for data that's the same for everyone.
- `ETag` or `Last-Modified` on reads lets clients revalidate with `If-None-Match` and get a `304`.
- Responses that differ by a request header (`Authorization`, `Accept-Language`) send `Vary`.

## Webhooks

When the API notifies clients, each event has an `id`, a `type`, a timestamp and the resource (or its ID). Sign the payload with a shared secret (an HMAC of the timestamp and body, in a header), so receivers can verify it and reject replays; retry with backoff on non-2xx; and document that delivery is at least once, so receivers deduplicate by event ID.
