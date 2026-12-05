---
name: mukiflow-azure-entra-identity
description: Identity and access on Azure - Microsoft Entra ID, managed identities, RBAC, app registrations, Conditional Access impact - least privilege.
---

1. Prefer managed identity (system- or user-assigned) for Azure resources and workload identity for AKS/GitHub/Azure DevOps; no client secrets where avoidable.
2. RBAC at the smallest scope (resource > resource group > subscription); built-in roles first; custom roles only with a reason.
3. App registrations: minimal API permissions, certificate credentials over secrets with expiry, documented owners.
4. APIs validate tokens properly (issuer, audience, expiry, scopes/roles) with Microsoft.Identity.Web or MSAL; never decode-only.
5. Every role assignment lives in IaC and is listed in the PR for review; no standing Owner rights for automation.
