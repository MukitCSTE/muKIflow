---
name: mukiflow-finops-cost
description: Keep cloud cost in check - size resources right, estimate cost diffs, avoid waste - for any infrastructure change.
---

1. Estimate the cost difference of the change (Infracost if configured) and put it in the PR.
2. Right-size: start small with autoscaling; avoid premium tiers without a stated need.
3. Set budgets/alerts and log retention through IaC; delete unused resources the change replaces.
4. Prefer reserved/spot/scale-to-zero options the team already uses for non-critical workloads.
5. Flag any change above the team's cost threshold for the human.
