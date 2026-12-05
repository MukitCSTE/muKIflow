---
description: Run this repo's MUKIFLOW verify command (lint + tests) and the deterministic checks
allowed-tools: Bash(.mukiflow/verify.sh:*), Bash(mukiflow-checks:*)
---
!`.mukiflow/verify.sh 2>&1 | tail -n 40; echo "verify exit: $?"`

!`mukiflow-checks origin/HEAD 2>&1 | tail -n 60`

Lead with PASS or FAIL. If anything failed: the first real error, the file, and the smallest fix. One next step.
