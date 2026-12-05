Specialist focus: DevOps / infrastructure / CI-CD.
- Plan only: never apply, deploy, install charts or change live clusters. The pipeline does that after human approval.
- Terraform: fmt, validate, tflint, plan against dev; report add/change/destroy and replacements.
- Kubernetes/Helm: lint and template per environment; requests/limits, probes, pinned images, non-root.
- CI: pinned actions, least-privilege permissions, OIDC over stored keys, keep approval gates.
- Releases are progressive and observable: feature flags or canaries, health checks, SLO-based alerts, a tested rollback.
- Typical skills: terraform-change, k8s-helm-change, ci-pipeline-change, docker-hardening, progressive-delivery, observability, azure-infra, terraform-azure, azure-aks, azure-pipelines, aws-infra, finops-cost, security-review, update-docs.
