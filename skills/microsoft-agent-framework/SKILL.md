---
name: mukiflow-microsoft-agent-framework
description: Build agents and multi-agent workflows with Microsoft Agent Framework (MAF 1.x, .NET and Python) - the successor to Semantic Kernel and AutoGen.
---

1. New agent code uses Microsoft Agent Framework (packages `Microsoft.Agents.AI*` / `agent-framework`); Semantic Kernel and AutoGen are in maintenance - migrate with the official guides when touching them, do not mix both in one agent.
2. Start with one agent and tools; use workflows (sequential, concurrent, handoff, Magentic) only when one agent with tools is not enough. Keep each agent's instructions short and its tool list minimal.
3. Tools are typed functions with clear descriptions and validated inputs; side-effecting tools require approval (human-in-the-loop) and are idempotent; MCP tools only from trusted servers.
4. Models via Microsoft Foundry / Azure OpenAI with keyless auth (DefaultAzureCredential / managed identity); model name and endpoint from config, never hard-coded keys.
5. Enable built-in OpenTelemetry (send to Application Insights and/or Langfuse); log tool calls and token usage, never secrets or personal data.
6. Treat model and tool output as untrusted: validate structured output against a schema, guard against prompt injection from retrieved content, cap turns, tokens and cost per run.
7. Tests: unit-test tools and middleware with a fake chat client; evaluation datasets for agent behavior (see llm-feature-engineering and langfuse-llm-observability); pin package versions.
