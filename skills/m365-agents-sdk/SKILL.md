---
name: mukiflow-m365-agents-sdk
description: Ship agents to Microsoft Teams, Microsoft 365 Copilot and web chat with the Microsoft 365 Agents SDK (.NET, Python, JavaScript) on Azure Bot Service.
---

1. The Agents SDK is the channel and hosting layer (activities, state, auth); put the AI logic in Microsoft Agent Framework or the repo's orchestrator behind it - keep the two separable.
2. Register via Azure Bot Service with a managed identity or federated credential (no client secrets where avoidable); single-tenant unless the product needs multi-tenant.
3. Handlers per activity type; long work is acknowledged quickly and continued asynchronously (proactive messages) so channel timeouts are not hit.
4. User auth with OAuth/SSO connections; act on behalf of the user only with the scopes the feature needs; never log tokens or message content containing personal data.
5. State in durable storage (Cosmos DB / Blob) for production, memory storage only for local tests; test locally with the Microsoft 365 Agents Playground.
6. Check the SDK's supported runtime versions (for example the Python version range) before upgrading the app's runtime.
7. Adaptive Cards validated against the schema; deployment through IaC and the pipeline, Teams app manifest versioned in the repo.
