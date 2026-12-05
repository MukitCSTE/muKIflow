---
name: mukiflow-langfuse-llm-observability
description: Trace, evaluate and manage prompts for LLM and agent features with Langfuse (OpenTelemetry-based), self-hosted on Azure/AKS or Langfuse Cloud.
---

1. Instrument with the Langfuse SDK (Python/JS) or plain OpenTelemetry to the Langfuse OTLP endpoint; one trace per user request, spans for retrieval, model calls and tool calls, with session and user IDs (pseudonymous).
2. Match SDK and server versions: check the Langfuse compatibility table before upgrading either (major SDK versions require specific server versions).
3. Mask personal data and secrets before export (masking function / span processor); keys LANGFUSE_PUBLIC_KEY / LANGFUSE_SECRET_KEY / LANGFUSE_HOST come from Key Vault, never the repo.
4. Prompts managed in Langfuse are versioned and labeled (production/staging); code fetches by label with a cached fallback so a Langfuse outage does not break the app.
5. Evaluate: datasets of real cases, experiments on every prompt or model change, LLM-as-a-judge plus deterministic checks; record scores and compare against the baseline before release.
6. Self-hosting on AKS: official Helm chart, managed PostgreSQL, ClickHouse, Redis and Blob storage per the docs, private networking, backups and an upgrade plan between major versions.
7. Track cost and latency per feature and model in dashboards; alert on regressions like any other SLI.
