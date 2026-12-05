---
name: mukiflow-build-error-fix
description: Fix a failing build, type check or CI job with the smallest change, starting from the first real error.
---

1. Reproduce locally with the exact command CI runs (read the workflow file). Capture the first real error, not the cascade after it.
2. Classify: syntax/type error, missing import or dependency, version mismatch, environment/config, flaky test.
3. Fix the cause in the smallest change. Do not silence errors (no `any`, no `# type: ignore`, no skipped tests) unless the playbook says so.
4. Environment or secret problems are not code fixes: stop and report them for the human.
5. Re-run the full verify command; report before/after.
