# Modeling

## Start from the questions

Before any table, list what the app will ask the data, as near to real queries as you can:

| Question | Filter | Sort | How often |
|---|---|---|---|
| A customer's recent orders | `customer_id` | `created_at desc` | Every account page |
| Unpaid orders older than a week | `status`, `created_at` | `created_at` | Nightly job |
| Order with its lines and products | `order_id` | | Every order page |

This table drives keys and indexes, and shows where a design forces a slow query before any code exists.

## Entities and relationships

- One table per thing the business talks about (customer, order, order line, product), named in the project's convention (plural or singular, `snake_case` in PostgreSQL).
- **One to many:** a foreign key on the many side (`orders.customer_id`).
- **Many to many:** a join table with a foreign key to each side and a unique constraint on the pair; give it its own columns when the link has data (a role, a quantity).
- **One to one:** a foreign key that is also unique, usually to split rarely used or sensitive columns from a busy table.

## Invariants

Write each rule the data must obey, then enforce it in the database:

| Rule | Constraint |
|---|---|
| Every order has a customer | `NOT NULL` foreign key |
| An email is used once, ignoring case | Unique index on `lower(email)` |
| A quantity is positive | `CHECK (quantity > 0)` |
| A status is one of a known set | `CHECK (status IN (...))`, or a lookup table if the set changes often |
| A room can't be double-booked | PostgreSQL exclusion constraint on the time range |
| Deleting a customer with orders is refused | `ON DELETE RESTRICT` (the default `NO ACTION`) |

Rules the database can't express (across many rows, or calling other systems) live in one place in the application, with a test.

## Normalize, then denormalize on evidence

Store each fact once: a customer's name lives on `customers`, not copied onto every order. Copy or precompute only when a measured query needs it (see `jbf-db-performance`), and then say what keeps the copy in sync (a trigger, a job, the write path).

Exceptions that are deliberate, not denormalization: values that must not change when the source changes (the price on an order line at the time of purchase, the shipping address used).

## JSON columns

Use JSON (`jsonb` in PostgreSQL, `JSON` in MySQL, text with JSON functions in SQLite) for data that is genuinely variable per row and read as a whole: provider payloads, user settings, optional attributes. Anything the app filters, joins or enforces rules on gets a real column. Validate the shape in the application, and in PostgreSQL with a `CHECK` on `jsonb_typeof` at least.

## Common columns

Follow the project. Typical:

- a primary key (`types.md` for the choice)
- `created_at` and `updated_at` with time zone, set by the database or the ORM consistently
- soft deletes (`deleted_at`) only when the product needs undo or retention; they complicate every unique constraint and query, so ask first
- multi-tenant tables carry `tenant_id` on every row, in every index that serves tenant queries, and in PostgreSQL optionally enforced with row-level security
