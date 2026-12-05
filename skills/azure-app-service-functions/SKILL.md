---
name: mukiflow-azure-app-service-functions
description: Build and run apps on Azure App Service, Container Apps and Azure Functions - slots, scaling, configuration, identity.
---

1. Configuration via app settings with Key Vault references; managed identity for downstream access.
2. Deploy to a staging slot (or Container Apps revision), warm up, health-check, then swap; rollback = swap back.
3. Functions: idempotent triggers, retry policies, poison/dead-letter handling, durable functions for long workflows; mind cold start and timeouts.
4. Scaling rules tied to real signals (HTTP concurrency, queue length); set max instances to protect dependencies and cost.
5. Health check endpoint, Application Insights enabled, HTTPS only, minimum TLS 1.2, FTP disabled.
