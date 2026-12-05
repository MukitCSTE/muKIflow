---
name: mukiflow-azure-aks
description: Run workloads on Azure Kubernetes Service - workload identity, ingress, autoscaling, upgrades, policy - through IaC and Helm/GitOps only.
---

1. Cluster changes via Terraform/Bicep; app changes via Helm/Kustomize/GitOps (Flux, Argo CD) - never kubectl edits on shared clusters.
2. Pods use Microsoft Entra Workload ID (federated credentials) to reach Key Vault, storage and databases; no secrets in manifests (Key Vault CSI driver).
3. Requests/limits, readiness/liveness/startup probes, PodDisruptionBudgets, HPA (or KEDA for queues), anti-affinity across zones.
4. Security: Azure Policy for Kubernetes / admission rules, non-root, read-only root filesystem, network policies, images from ACR only.
5. Upgrades: node pools upgraded in surge mode with PDBs; test the Kubernetes version in staging first; document rollback.
