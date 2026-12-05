---
name: mukiflow-e2e-playwright
description: Write or run end-to-end browser tests with Playwright for a user flow, stable and independent.
---

1. Use the repo's existing Playwright setup and conventions; do not add a second e2e framework.
2. One test per user flow from the acceptance criteria. Select elements by role, label or test id, never by brittle CSS paths.
3. No fixed sleeps; wait for visible state. Each test sets up its own data and cleans up.
4. Run headless, record a trace on failure, and attach the failing screenshot path in the handoff.
5. With the Playwright MCP, you can explore the page first to find stable selectors.
