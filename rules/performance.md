# Rule: performance by default (measure, do not guess)
- No N+1 queries, no unbounded lists: paginate, batch, project only needed fields.
- Async/non-blocking I/O where the stack is async; timeouts on every network call.
- Cache only with a clear key, TTL and invalidation; never cache per-user data globally.
- Optimize only with a measurement (profile, benchmark, query plan) and state the before/after.
- Watch hot paths: no heavy work per request that can run once at startup or in the background.
