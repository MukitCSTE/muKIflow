---
name: mukiflow-azure-pipelines
description: Azure DevOps Pipelines (YAML) - templates, stages, environments with approvals, service connections with workload identity, caching.
---

1. YAML only (no classic pipelines); shared logic in templates (`template:`/`extends:`) with typed parameters; one pipeline per deployable.
2. Stages: build once (versioned artifact) -> deploy dev -> staging -> prod; prod uses an Environment with approvals and checks (Gate 3 stays human).
3. Service connections use workload identity federation (OIDC), least-privilege RBAC per environment; secrets from Key Vault-linked variable groups, never inline.
4. Pin task and template versions; cache dependencies (Cache@2) keyed on lockfiles; fail fast on lint and tests before deploy stages.
5. Validate with a branch run or `az pipelines run --branch`; never change pipelines in the portal.
