---
name: mukiflow-authorized-security-testing
description: Defensive security testing of YOUR OWN staging apps - passive DAST (ZAP baseline), header and TLS checks, auth tests - only on allowlisted targets.
---

Scope rule: test only URLs listed in MUKI_PENTEST_TARGETS (your staging). Never production, never third-party or unknown hosts. No brute force, exploitation, denial of service or data destruction - those tools are blocked by the guard.

1. Confirm the target is in MUKI_PENTEST_TARGETS; otherwise stop and report.
2. Passive scan: `docker run -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t <url>` (or the repo's DAST job).
3. Check security headers, TLS config, cookie flags, CORS, error leakage, and that protected endpoints reject missing/expired/other-user tokens.
4. Map each finding to OWASP and to the code that causes it; propose the fix and a regression test.
5. Write findings to the artifacts folder; severity per finding; nothing sensitive in the PR body.
