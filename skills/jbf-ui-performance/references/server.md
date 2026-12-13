# Server

- **Deduplicate within a request.** Wrap data functions called from several components in React's `cache()`, with primitive arguments so repeated calls match. The current user and the current account are the usual candidates.
- **Cache across requests** when the data map allows it: the framework's cache (`"use cache"` with a tag and lifetime in Next.js 16, `unstable_cache` or fetch options in 15), or a small in-memory LRU for hot lookups on long-lived servers. Never share personal data across users.
- **Send less across the server/client boundary.** Every prop passed to a client component is serialized into the HTML and the RSC payload. Pass the fields rendered, not whole records, and avoid passing the same large object to several client components.
- **Hoist static work.** Files, fonts and config read on every request (a logo, a font file for OG images) are read once at module load.
- **Keep request data out of module scope.** A module-level variable written during a request leaks between users and requests. Request data lives in arguments, `cache()`, or the framework's request APIs.
- **Do side work after responding.** Logging, analytics and emails go in `after()` (Next.js) or a queue.
- **Find the slow query.** When server time dominates, time each data call; a missing database index or an N+1 loop often outweighs everything else. Fix it at the data layer.
