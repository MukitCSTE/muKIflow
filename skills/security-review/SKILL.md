---
name: mukiflow-security-review
description: Review a change for security issues before it reaches a human reviewer.
---

Check the diff for:
1. Injection: SQL, shell, template, path traversal, unsafe deserialization, XSS / unsafe DOM APIs.
2. AuthN/AuthZ: every new endpoint or action checks who the caller is and what they may do.
3. Secrets: nothing hard-coded, nothing logged, nothing in config committed to git.
4. Dependencies: new packages are maintained and pinned; run the repo's audit command (`npm audit`, `pip-audit`, `trivy fs .`, `gitleaks detect`) if available.
5. Infra: public exposure, wide IAM permissions, disabled encryption or TLS.

Report each finding with severity (blocker / should-fix / nit), file:line and the fix.
