---
name: mukiflow-unit-testing
description: Write fast, isolated unit tests for any language (xUnit/NUnit, JUnit, pytest, Jest/Vitest, Go test) that pin behavior, not implementation.
---

1. Use the repo's framework and naming. One behavior per test; Arrange-Act-Assert; descriptive names ("returns 404 when order missing").
2. Cover per unit: happy path, boundaries (empty, null, max), error paths, and the bug being fixed.
3. Isolate: mock only at boundaries (I/O, clock, network, randomness); never mock the unit under test.
4. Deterministic: inject time and random; no sleeps, no shared state, no test order dependence.
5. Run the changed tests and the suite; report coverage for changed lines if the repo measures it.
