---
name: mukiflow-terraform-azure
description: Terraform on Azure - azurerm and azapi providers, Azure Verified Modules, remote state in Storage with Entra auth, OIDC in CI, AKS and landing-zone conventions.
---

1. Providers pinned (`azurerm`, `azapi` for features azurerm lacks); `required_version` set; lock file committed.
2. Prefer Azure Verified Modules (AVM) or the platform team's modules over hand-written resources; pin module versions.
3. State: remote backend in an Azure Storage account with Entra ID auth (`use_azuread_auth`), versioning and soft delete, one state per environment and component; never local state for shared infra.
4. CI auth with OIDC / workload identity federation (`use_oidc`); plan on PR and post the summary, apply only from the pipeline after approval.
5. Naming, tags (owner, cost-center, environment) and regions from variables/locals; no secrets in variables or outputs - read from Key Vault at runtime instead.
6. AKS via AVM or the azurerm cluster resource: Entra-integrated RBAC, workload identity and OIDC issuer enabled, private cluster or authorized IP ranges, separate system and user node pools, automatic upgrade channel chosen deliberately.
7. Run fmt, validate, tflint (azurerm ruleset), checkov/trivy; explain every replace or destroy in the plan before the PR gate.
