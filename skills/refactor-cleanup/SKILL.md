---
name: mukiflow-refactor-cleanup
description: Remove dead code and simplify without changing behavior, proven by tests before and after.
---

1. Run the tests first and record the result; refactoring starts green.
2. Find dead code with the repo's tools (unused exports, unreachable branches, unused dependencies) and search for dynamic usage before deleting.
3. Change one thing at a time: delete, inline, rename or extract. Behavior stays identical; public APIs stay unless the playbook says otherwise.
4. Run tests after each step; commit each step separately.
5. Report what was removed or simplified and the net line change.
