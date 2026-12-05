---
name: mukiflow-runbook-writing
description: Write on-call runbooks that a tired engineer can follow at 3 a.m. - symptoms, checks, safe actions, escalation.
---

1. One runbook per alert or failure mode, linked from the alert.
2. Start with impact and symptoms, then numbered checks with the exact commands/KQL queries and expected output.
3. Safe mitigations first (scale out, fail over, flag off, roll back) with how to verify each worked.
4. Escalation: who, when, and what data to bring. Never include secrets.
5. Keep it next to the code (docs/runbooks) and update it in the same PR that changes the behavior.
