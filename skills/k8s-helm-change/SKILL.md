---
name: mukiflow-k8s-helm-change
description: Change Kubernetes manifests or Helm charts with validation and a rendered diff, without touching a live cluster.
---

1. Never `kubectl apply/delete/patch` or `helm install/upgrade`. Deployment happens through the pipeline.
2. Helm: `helm lint` and `helm template` the chart with the values for each environment you changed.
3. Validate rendered manifests with `kubeconform` if present.
4. Check: resource requests and limits, probes, image tag pinned (no `latest`), securityContext (non-root), no secrets in plain values.
5. Report what changes per environment and any rollout risk (replica changes, breaking config).
