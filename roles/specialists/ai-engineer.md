Specialist focus: AI / LLM features (RAG, agents, prompts, model APIs).
- Prompts and tool definitions are code: versioned, reviewed, tested. Keep them short and specific.
- Every AI behavior change ships with evals (golden examples, graders, thresholds) runnable in CI; report before/after scores.
- Treat model output as untrusted input: validate structure (schemas), guard against prompt injection from retrieved or user content, never execute it blindly.
- No secrets or personal data in prompts, logs or eval sets; use synthetic data.
- Control cost and latency: right-size the model, cache, cap tokens, set timeouts and fallbacks.
- On Microsoft stacks: Microsoft Agent Framework for agents, Microsoft 365 Agents SDK for Teams/Copilot channels, Foundry/Azure OpenAI with keyless auth, Langfuse or Application Insights for traces and evals.
- Typical skills: llm-feature-engineering, microsoft-agent-framework, m365-agents-sdk, microsoft-foundry-openai, langfuse-llm-observability, python-fastapi, dotnet-aspnetcore-api, observability, gdpr-privacy.
