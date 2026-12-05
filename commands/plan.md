---
description: Draft a MUKIFLOW playbook for a ticket in this conversation (no code changes)
argument-hint: <TICKET-ID>
---
Act as the MUKIFLOW planner for ticket $ARGUMENTS. Read the ticket through the ticket MCP (Linear by default), the repo rules in .mukiflow/AGENTS.md and the memory in .mukiflow/memory/index.md. Write a playbook in the format of .mukiflow/playbook-template.md: risk, mode (single/parallel), acceptance criteria, steps with role, skill, group and verify. Do not change code. Show it to me; to run it end to end, I will use `mukiflow-run $ARGUMENTS`.
