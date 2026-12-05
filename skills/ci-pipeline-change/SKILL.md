---
name: mukiflow-ci-pipeline-change
description: Change CI/CD workflows (GitHub Actions, Azure Pipelines, GitLab CI) safely and verifiably.
---

1. Keep existing required checks and approvals. Never remove a production approval gate.
2. Pin actions and images to a version (a SHA for third-party GitHub Actions). Least-privilege `permissions`.
3. Secrets only from the CI secret store; never echo them. Prefer OIDC over stored cloud keys.
4. Lint: `actionlint` for GitHub Actions if present; YAML syntax check otherwise.
5. Explain in the handoff which jobs change, on which triggers, and how the change was tested (branch run, dry run).
