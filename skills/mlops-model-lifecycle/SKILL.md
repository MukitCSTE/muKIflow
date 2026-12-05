---
name: mukiflow-mlops-model-lifecycle
description: MLOps for training and releasing models - reproducible pipelines, Azure ML / MLflow registry, versioning, CI/CD with evaluation gates.
---

1. Training is a pipeline (Azure ML pipelines, MLflow projects, or the repo's orchestrator): pinned environment, versioned data and code, fixed seeds.
2. Track experiments (MLflow/Azure ML): parameters, metrics, artifacts, data version; register models with lineage.
3. Promotion gates: evaluation on a held-out set, fairness/robustness checks, comparison against the current production model; humans approve promotion.
4. Package models with their environment (container or managed endpoint); version endpoints; canary or blue/green rollout.
5. Never commit data or model binaries to git; secrets via managed identity and Key Vault.
