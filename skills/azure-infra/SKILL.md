---
name: mukiflow-azure-infra
description: Azure infrastructure via Terraform/Bicep - AKS, App Service, Key Vault, networking, managed identity - plan only.
---

1. Change Azure only through the repo's IaC (Terraform azurerm or Bicep); never with the portal or az write commands (blocked).
2. Managed identity and Key Vault references instead of keys; RBAC least privilege, scoped to resource groups.
3. Private endpoints and network rules for data services; no public access by default.
4. Tags, naming and region per repo conventions; diagnostic settings to Log Analytics.
5. `terraform plan` / `az deployment what-if` only; report changes and cost impact for the human.
