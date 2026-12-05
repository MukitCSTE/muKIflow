---
name: mukiflow-microsoft-foundry-openai
description: Use models on Microsoft Foundry / Azure OpenAI in production - keyless auth, deployments, quotas, content safety, private networking, evaluation.
---

1. Keyless: Entra ID auth with managed identity (Cognitive Services OpenAI User role); disable local key auth where policy allows.
2. Model deployments defined in IaC with explicit versions; plan quota/throughput (standard vs provisioned) and handle 429s with backoff and fallback deployments.
3. Content safety filters and prompt shields configured per deployment; app-level checks for jailbreaks and data leaks on top.
4. Private endpoints and disabled public network access for production resources; data residency per company policy (EU regions).
5. Evaluations (Foundry evaluation SDK or Langfuse) on a fixed dataset before switching model versions; record cost and latency.
6. Never send secrets or unnecessary personal data in prompts; log only what privacy rules allow.
