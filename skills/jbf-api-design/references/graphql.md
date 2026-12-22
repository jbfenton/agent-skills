# GraphQL schemas

The schema is the contract. The rules for tasks first, consistency and additive change all apply; this file covers what's different. Detect the server library (Apollo Server, GraphQL Yoga, Strawberry, Hot Chocolate, graphql-java, etc.) and follow its conventions for schema-first SDL or code-first types.

## Types

- Name types for the domain (`Order`, `Customer`), not for storage or screens. Fields in `camelCase`, types in `PascalCase`, enum values in `SCREAMING_SNAKE_CASE`.
- **Nullability is a promise.** A non-null field (`String!`) that fails takes its parent down with it (the null propagates up to the nearest nullable field), so mark a field non-null only when it can't fail independently: IDs, scalars stored on the same row. Fields resolved from another service or table are often better nullable. Arguments and input fields are the reverse: make them non-null when they're required.
- `ID` for identifiers, opaque to clients. Global IDs (type plus key, encoded) let clients refetch any object through a `node(id:)` query, which some client libraries expect.
- Custom scalars (`DateTime`, `URL`, `Money`) for values with a format, each with its serialization documented.
- Interfaces for types that share fields and are queried together (`Node`, `Timestamped`); unions for results that can be unrelated types (a search returning `Order | Customer`).

## Lists and pagination

Any list that can grow is a connection, following the cursor connections convention most clients understand:

```graphql
type Query {
  orders(first: Int, after: String, filter: OrderFilter): OrderConnection!
}
type OrderConnection {
  edges: [OrderEdge!]!
  pageInfo: PageInfo!
}
type OrderEdge {
  cursor: String!
  node: Order!
}
type PageInfo {
  hasNextPage: Boolean!
  endCursor: String
}
```

Enforce a maximum `first` on the server. Plain lists (`[Tag!]!`) only for lists that are small by nature.

## Mutations

- One mutation per user action, named verb first: `cancelOrder`, not `updateOrder(status:)` for everything.
- One input argument and one payload type per mutation: `cancelOrder(input: CancelOrderInput!): CancelOrderPayload!`. Both can gain fields later without breaking callers.
- The payload returns the changed objects, so client caches update without a refetch.
- Use `@oneOf` input objects (part of the current GraphQL spec) when exactly one of several inputs must be set, if the server library supports it.

## Errors

Two kinds, kept apart:

- **Expected outcomes** the client should handle (validation failed, not found, not allowed, conflict) are part of the schema: a union payload (`CancelOrderResult = CancelOrderSuccess | OrderNotFound | OrderAlreadyShipped`) or a `userErrors: [UserError!]!` field on the payload with a `code`, `message` and `field` path. Pick one style for the whole schema.
- **Unexpected failures** go in the top-level `errors` array with an `extensions.code`; the message is safe to show and carries no internals.

## Evolution

GraphQL APIs usually don't version. Add fields and types freely; mark old fields `@deprecated(reason: "Use totalAmount.")`; remove them only after usage (from operation logs or persisted queries) shows no client asks for them. Breaking changes are the same as REST: removing or renaming, changing a type, making nullable non-null in an argument or non-null nullable in an output, adding a required argument.

## Protecting the server

- **N+1:** a list of 50 orders each resolving `customer` is 51 queries unless resolvers batch per request (DataLoader or the library's equivalent). Design with that in mind; `jbf-db-performance` measures it.
- **Cost limits:** set a maximum query depth and a complexity or cost limit (list fields multiply by their `first`), and a timeout. Without them, one nested query can take the server down.
- **Persisted or trusted operations** for first-party clients: the server accepts only known operation hashes, which closes off arbitrary queries.
- **Introspection** off in production for private APIs, if the project prefers; it's on in development.

## Checks

- The schema builds and validates in the library.
- For a Change, diff the schema against the deployed one with the project's tool (GraphQL Inspector's `diff` command, or the schema registry's check) and classify each change.
- Run the review list in `checks.md`, reading "endpoint" as "field or mutation".
