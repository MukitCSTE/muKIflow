---
name: mukiflow-integration-testing
description: Test components together with real dependencies (database, queue, HTTP) using containers or in-memory fakes the repo already uses.
---

1. Pick the seam: API endpoint, repository against a real DB, message consumer with a real broker.
2. Use Testcontainers / docker compose / the repo's test fixtures; never shared or production environments.
3. Seed minimal data per test and clean up; tests run in any order and in parallel.
4. Assert on observable outcomes (HTTP response, rows written, messages published), not internals.
5. Keep the slow suite separate if the repo does (tags/categories) and document how to run it.
