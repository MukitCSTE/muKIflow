---
name: mukiflow-write-tests
description: Add or update automated tests that prove a change works, using the repo's existing test framework and style.
---

1. Use the framework and folder the repo already uses; never add a new test framework.
2. Test behavior, not implementation: inputs, outputs, side effects, error cases.
3. Cover: the happy path, one edge case, one failure case per acceptance criterion.
4. No sleeps, no real network, no shared state between tests. Mock at the boundary the repo already mocks.
5. Run the tests and paste the exact command and result into your handoff note.
