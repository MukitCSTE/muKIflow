---
name: mukiflow-release-verify
description: Verify a release after deploy - pipeline status, health endpoints, smoke test in a browser, error signals.
---

1. Pipeline: confirm every job for the release commit finished green (`gh run list --commit <sha>`). Read the logs of anything not green.
2. Health: call the health/readiness endpoints of the deployed environment; expect 2xx.
3. Smoke: with the Playwright MCP, open the app, check the main page and the feature from the ticket, and look for console errors.
4. Signals: if a monitoring MCP (Sentry, Grafana, Datadog) is connected, compare error rate and latency for 15 minutes after deploy with the hour before.
5. Report PASS/FAIL with evidence. Never change anything in the environment.
