---
name: mukiflow-azure-monitor-kql
description: Observe Azure workloads - Application Insights, Log Analytics, KQL queries, alerts, workbooks - defined as code.
---

1. Apps send telemetry via OpenTelemetry / Application Insights SDK with cloud role names and correlation IDs; no personal data in custom dimensions.
2. Write KQL that is selective first (time filter, table, where) then summarizes; test queries in Log Analytics against a short window.
3. Alerts as code (Terraform/Bicep scheduled query rules, metric alerts) tied to SLOs, with action groups and runbook links; avoid noisy thresholds.
4. Dashboards/workbooks in IaC; log retention and diagnostic settings set per environment (cost).
5. For incidents, save the KQL used as evidence in the runbook or postmortem.
