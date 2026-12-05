---
name: mukiflow-rollback-and-incident
description: When a release breaks something - assess impact, propose rollback or forward fix, and write the incident note. Humans execute.
---

1. Impact first: what is broken, for whom, since when (pipeline logs, health checks, monitoring MCP).
2. Find the cause: the merged diff, recent config changes, dependency updates. Cite file:line.
3. Recommend one: revert PR (fastest safe path, prepared as a branch for the human), or a small forward fix with a test. Never deploy, roll back or change environments yourself.
4. Classify: simple (agent-safe code/test fix) | config (secret, env var, permission - human) | big (unclear, data or prod risk - human).
5. Write an incident note: timeline, impact, cause, fix, follow-ups. Keep it factual and blameless.
