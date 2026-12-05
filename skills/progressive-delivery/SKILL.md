---
name: mukiflow-progressive-delivery
description: Release changes safely - feature flags, canary or staged rollouts, SLO-based health gates and fast rollback.
---

1. Risky behavior goes behind a feature flag (the repo's flag system), default off, with an owner and removal ticket.
2. Roll out in stages (internal, small percentage, all) or canary through the pipeline; never big-bang for risky changes.
3. Gate each stage on health: error rate, latency and the SLO from monitoring; define the abort threshold in the plan.
4. Rollback is one action (flag off, previous image, revert PR) and is written in the playbook.
5. Remove the flag and dead path once fully rolled out.
