---
name: mukiflow-llm-feature-engineering
description: Build or change an LLM feature (prompt, RAG, agent, tool use) with evals, guardrails, cost control and safe handling of model output.
---

1. Define success first: 10-50 golden examples with expected outputs or grading rules; store them with the code.
2. Change prompts/tools in small steps; run the eval set before and after; keep the score history in the PR.
3. Validate model output against a schema; handle refusals, empty and malformed answers; never execute output without checks.
4. Defend against prompt injection: separate instructions from retrieved/user content, restrict tools, allowlist actions.
5. Set model, max tokens, timeout, retries and a fallback; log latency, tokens and errors without personal data.
