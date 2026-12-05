---
name: mukiflow-kubernetes-operations
description: Operate Kubernetes workloads reliably - rollouts, probes, resources, autoscaling, debugging - read-only on live clusters.
---

1. Investigate read-only: `kubectl get/describe/logs/top`, events, and metrics; agents never mutate live clusters (blocked).
2. Common fixes go to manifests/Helm values: right-size requests/limits from real usage, fix probes (startup probe for slow boots), add PDBs.
3. Rollouts: maxUnavailable/maxSurge tuned, progressive delivery for risky changes, rollback via previous revision in the pipeline.
4. Autoscaling: HPA on CPU/memory or custom/KEDA metrics; cluster autoscaler limits; protect dependencies with max replicas.
5. Record diagnosis commands and findings in the runbook.
