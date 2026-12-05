---
description: Show MUKIFLOW ticket drafts waiting for your decision (create, add to existing, discard)
allowed-tools: Bash(mukiflow-ticket:*)
---
!`mukiflow-ticket --list 2>&1`

For each draft, show its type and title in one line. Ask the user what to do with each one: create new (c), add to an existing ticket (u KEY), or discard (n). Run `mukiflow-ticket --decide <draft> <c|u KEY|n>` only for the decisions the user gives. Never create or update a ticket without the user's explicit choice.
