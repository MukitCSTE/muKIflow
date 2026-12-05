---
name: mukiflow-sre-slo
description: Define and use SLIs, SLOs and error budgets - alerting on user impact, burn-rate alerts, release decisions.
---

1. Pick SLIs users feel: availability (good requests / all), latency (p95/p99 under X ms), freshness or correctness for data jobs.
2. Set SLOs with the service owner (e.g. 99.9% over 28 days); write them as code next to the service.
3. Alert on error-budget burn rate (fast and slow windows), not on raw CPU or single errors; every alert has a runbook link and an owner.
4. Use the budget: when it is exhausted, prioritize reliability work and slow risky releases; record the decision.
5. Review SLOs quarterly with real data.
