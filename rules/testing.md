# Rule: testing
- Every behavior change has a test that failed before the change and passes after it.
- Changed code should be covered; do not lower existing coverage. Never delete or weaken a test to make a build green.
- Tests are deterministic: no real network, no sleeps, no order dependence.
