---
name: mukiflow-observability
description: Add useful logs, metrics and traces (OpenTelemetry) so problems are visible in production without leaking data.
---

1. Structured logs with the repo's logger; correct levels; include correlation/trace IDs; never log secrets or personal data.
2. Metrics for what matters: request rate, errors, duration (RED) or utilization, saturation, errors (USE).
3. Traces via OpenTelemetry instrumentation for new external calls and queues.
4. Add or update alerts/dashboards only through the repo's IaC or config, not by hand.
5. Document new signals in the runbook.
