# Design and patterns: why MUKIFLOW works the way it does

MUKIFLOW is not "many agents chatting". It is a **predefined workflow with human gates**, where each step is the simplest pattern that does the job. This page explains each choice and where it comes from.

## The principles behind it

| Principle | What MUKIFLOW does | Source |
| --- | --- | --- |
| Start with the simplest solution; add complexity only when it pays | Plain scripts for dispatch, checks and gates; one agent per step by default | Anthropic, [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents) |
| Workflows for well-defined tasks, agents for open-ended ones | The SDLC is a fixed workflow; agents work freely only inside a step | same |
| Keep the AI on a leash; a human-controlled autonomy slider | Three gates, plus opt-in switches (`MUKI_AUTO_MERGE`, `MUKI_AUTO_FIX`, `MUKI_AUTO_REVERT`) that move the slider per team | Andrej Karpathy, *Software Is Changing (Again)*, YC AI Startup School 2025 |
| Fast generation-verification loop | Small PRs, test-first, deterministic checks before any LLM review, a one-page playbook to approve | same |
| Context engineering: the smallest set of high-signal tokens | Fresh session per step, 20-line handoff notes, short memory index, skills loaded on demand, MCP tools only for roles that need them | Anthropic, [Effective context engineering for AI agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) |
| Separate the doer from the judge | Reviewers, security and reliability reviewers never wrote the code they judge; evaluator-optimizer fix loop, max 3 rounds | Anthropic, [Harness design for long-running application development](https://www.anthropic.com/engineering/harness-design-long-running-apps) |
| Structured artifacts bridge sessions | Brief -> playbook -> handoff notes -> review files; each agent reads files, not chat history | Anthropic, [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) |
| Explore, plan, then code; verify with tests | Triage and planner never edit code; tests first; `verify.sh` must pass before an agent may stop | [Claude Code best practices](https://code.claude.com/docs/en/best-practices) |
| Skills as progressive disclosure | Only skill names and one-line descriptions sit in the planner's context | Anthropic, [Equipping agents for the real world with Agent Skills](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills) |
| Sandbox instead of permission prompts | OS sandbox (Seatbelt / bubblewrap) with network and write allowlists, plus guard hooks | Anthropic, [Beyond permission prompts](https://www.anthropic.com/engineering/claude-code-sandboxing) |
| Measure delivery, not vibes | DORA metrics, gate time, cost per ticket, pass@k evals on past tickets | DORA research ([dora.dev](https://dora.dev)) |

## One agent, many playbooks (the default)

The default unit of work is **one agent running one playbook**: the steps of a ticket, in order, in one session, each naming the skill to load. Reusable knowledge lives once in skills, rules and the memory index - "stored once, linked as a rule" - instead of in a new agent per task. A definition of done with 5-10 evidence-based checks makes "finished" verifiable. Multiple agents are the exception described below, proposed by the planner, challenged by the plan reviewer and shown to you at Gate 1.

## Single playbook vs parallel groups vs multi-agent

The planner chooses a **mode** for every ticket and the plan reviewer checks it. The rule of thumb:

| Mode | Use when | Cost | Example |
| --- | --- | --- | --- |
| **single** (default) | Steps depend on each other or touch the same files; most tickets | 1x | Add an endpoint + its test + docs |
| **parallel groups** | 2-3 truly independent parts that touch different files | ~2-3x tokens, less wall-clock time | Terraform module change + UI banner + runbook |
| **multi-agent research** (not used for coding) | Open-ended, breadth-first exploration where directions are independent | ~several x tokens | Not part of the delivery path on purpose |

Why parallel coding is the exception: Anthropic's multi-agent research post notes that multi-agent systems mainly help by spending more tokens on breadth-first problems, that they are economic only when the task is valuable enough, and that most coding tasks have fewer truly parallel parts than research ([How we built our multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system)). So MUKIFLOW:

- runs **one builder** unless the playbook marks independent groups;
- gives each parallel group its **own git worktree and branch**, merges them with `--no-ff`, and re-runs all checks after the merge;
- caps agents at `MUKI_MAX_AGENTS` (default 3) to stay inside plan usage limits;
- uses **multiple reviewers** (security, reliability, accessibility, API contract) because judging is naturally parallel and independent - they read, they do not edit.

## Workflow patterns used

| Pattern (Anthropic naming) | Where |
| --- | --- |
| Prompt chaining with gates | triage -> plan -> plan review -> Gate 1 -> build -> checks -> review -> Gate 2 |
| Routing | Planner tags each step with a role and a skill; specialists get their role file |
| Orchestrator-workers | `mukiflow-run` (plain code) dispatches workers; the LLM never decides the control flow |
| Parallelization (sectioning) | Independent playbook groups; independent reviewers |
| Evaluator-optimizer | Review -> fix loop, max `MUKI_MAX_FIX` rounds, then escalate to you |

## Deliberately not done

- **No LLM scheduler.** Dispatch, queues, limits and retries are scripts: zero tokens, no improvising.
- **No fully autonomous merge or prod deploy by default.** Each step up the autonomy slider is an explicit setting.
- **No cloud MCPs in the pipeline.** Agents cannot reach Azure / Microsoft 365 MCP tools that could change live resources.
- **No long-running agents.** Every step is a fresh session; continuity lives in files and the memory repo.
