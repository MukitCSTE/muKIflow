---
name: mukiflow-add-feature
description: Implement a new behavior described in a playbook step, with tests, matching the repo's existing patterns.
---

1. Find the closest existing feature and copy its structure (naming, layering, error handling, logging).
2. Write a failing test for the acceptance criterion first, then the code to pass it.
3. Write the minimum code the step needs. Keep validation, error handling, auth checks and accessibility.
4. No new dependency unless the playbook says so. No refactors outside the step.
5. Run the repo's test and lint commands from AGENTS.md. Commit with a message that names the ticket.
