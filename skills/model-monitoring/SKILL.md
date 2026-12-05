---
name: mukiflow-model-monitoring
description: Monitor models in production - latency, errors, data drift, prediction drift, quality feedback - with alerts and retraining triggers.
---

1. Serve-level SLIs: latency, error rate, throughput per model version.
2. Data quality and drift on inputs (schema, ranges, distribution shift) and prediction drift on outputs; Azure ML data collection or the repo's tooling.
3. Ground-truth feedback loop where available; track quality metrics over time per segment.
4. Alerts with thresholds agreed with the owner; drift triggers an investigation or retraining pipeline, not an automatic production swap.
5. Log inputs only as privacy rules allow (GDPR); sample and anonymize.
