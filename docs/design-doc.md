# muKIflow design document

*The original design by MD Mukit Khan (December 2026) that the kit implements. It is written in the first person, from the point of view of one developer acting as PM for the agents.*

> **Where the kit differs today (v0.3.0):** gates are answered in the terminal, with `mukiflow-approve` or by a ticket comment (`/mukiflow plan y`) - Slack/Teams only notify, there are no approve buttons yet. Agents run through `claude -p` (phases 1-2); the Agent SDK move (phase 3) is not done. Jira is supported as well as Linear. Pixel Agent Desk, Codex and Paperclip are not included. The kit adds an OS sandbox, independent security / reliability / accessibility / API reviewers, test-first, Azure and SRE/MLOps skills. See the [README](../README.md) and [architecture diagrams](architecture.md) for the current behavior.

## Summary

MUKIFLOW turns a Linear ticket assigned to me into a reviewed, tested, deployed change, with me acting as PM at three approval gates. Agents do the analysis, planning, coding, security review and deploy checks; I make the decisions that matter: the plan, the PR and anything risky.

Design principles:

- **Simplest pattern that works.** One orchestrator with specialized workers. Add parallel agents only when tasks are truly isolated.
- **Humans own decisions, agents own toil.** Three gates: plan, PR, merge. Config, secrets and big failures always come back to me.
- **Context engineering over prompt length.** Each agent gets only the context its step needs, and returns a short summary instead of a full log.
- **Reusable by default.** Playbooks, skills, hooks and guardrails are versioned templates, copied into each repo and improved after every ticket.
- **Measurable.** Every run logs tokens, cost, time and outcome, so the workflow can prove its value.

## System at a glance

> [Diagram: system overview](architecture.md#1-system-overview)

I work through three channels; everything else goes through one orchestrator, which runs the agents and reads skills and memory from two shared repos. Only the pipeline changes environments.

## Scheduler and agent roles

A scheduler watches the task queue and gives each step to a free agent with the right role; if every agent of that role is busy, it spawns a new one, up to a limit. The scheduler is plain code (mukiflow-watch, with a file-based queue on my Mac), not an LLM, so dispatch costs no tokens and never improvises.

> [Diagram: scheduler and ticket pickup](architecture.md#3-how-tickets-are-fetched)

| Situation | Scheduler does |
| --- | --- |
| New ticket or next playbook step | Queues it by Linear priority |
| A free agent with that role exists | Assigns the step to it |
| All busy, role below its limit | Spawns a new agent in a fresh worktree |
| Role at its limit | Step waits; the Slack thread shows its place in the queue |
| Two steps touch the same files | Runs them one after another (lock per repo path) |
| Agent silent for 10 minutes | Restarts it once, then asks me |
| Agent idle for 15 minutes | Shuts it down to save cost |

The AI decides which agent a step needs; the scheduler only carries it out. The planner tags every playbook step with a role, choosing from the role descriptions below, for example `3. Rate-limit banner -> role: ui-dev, skill: add-feature`. The review agent checks those choices as part of Gate 1. Roles and starting limits (tune after the first weeks):

| Role | Picked when the step... | Skills | Model tier | Max parallel |
| --- | --- | --- | --- | --- |
| Triage | is a new ticket | repo-onboarding, explore-codebase | Cheap | 1 |
| Planner | needs a playbook | skill catalog, risk scoring | Strong | 1 |
| DevOps / Terraform dev | changes infra, Kubernetes or CI | terraform-change, terraform-module-upgrade, k8s-helm-change, ci-pipeline-change, docker-hardening | Mid | 3 |
| Backend dev | changes APIs, services or data | add-feature, fix-bug, dependency-upgrade | Mid | 2 |
| UI / frontend dev | changes screens, components or styles | add-feature, fix-bug, ui-component, accessibility-check | Mid | 2 |
| Test agent | needs tests written or run | write-tests, release-verify (Playwright) | Mid | 2 |
| Security agent | touches auth, secrets, dependencies or infra | security-review | Mid | 1 |
| Review agent | has a finished change or plan | Code review against AGENTS.md and best practice | Strong | 1 |
| Deploy verifier | follows a merge | release-verify, rollback-and-incident | Cheap | 1 |

An agent is not a long-running worker. A role is a file in `.claude/agents/` that fixes its skills, tools and model; every step starts a fresh session from that file, and memory gives continuity. Test and review always run in separate sessions from the dev agent, so no agent grades its own work.

```markdown
---
name: devops-dev
description: Implements Terraform, Kubernetes and CI changes from one playbook step
tools: Read, Edit, Write, Bash, Grep, Glob
model: sonnet
---
Follow AGENTS.md and the step's linked skill. Work only in your worktree.
Run terraform fmt, validate and plan against dev. Never apply.
Return: files changed, plan summary, open questions (max 20 lines).
```

## Running on Claude Max (no API key)

MUKIFLOW runs entirely on my Claude Max subscription: no API key, no extra bill. Signed in with the plan, Claude Code, `claude -p` and the Agent SDK all draw from the subscription's usage limits ([source](https://support.claude.com/en/articles/15036540-use-claude-agent-sdk-with-your-claude-plan)). The constraint is the usage limit, not money, so the scheduler manages usage.

Setup:

1. Run `claude setup-token` once and sign in with the Max account.
2. Store the token as `CLAUDE_CODE_OAUTH_TOKEN` in the scheduler's environment (OS keychain or secret store), never in a repo.
3. Keep `ANTHROPIC_API_KEY` unset everywhere; the scheduler refuses to start if it finds one, so nothing is billed pay-as-you-go.
4. Run the scheduler and agents on my own machine or a small always-on box. Phases 1 and 2 call `claude -p`; phase 3 moves to the Agent SDK on the same login.
5. GitHub Actions keeps running CI and deploys only; it needs no Claude access.

```bash
# scheduler pre-flight
if [ -n "$ANTHROPIC_API_KEY" ]; then
  echo "ANTHROPIC_API_KEY is set: refusing to run (would bill pay-as-you-go)"; exit 1
fi
[ -n "$CLAUDE_CODE_OAUTH_TOKEN" ] || { echo "Run: claude setup-token"; exit 1; }

# one agent step on the Max plan
claude -p "Run step 2 of .mukiflow/playbooks/LIN-123.md" \
  --model sonnet --max-turns 30 --output-format json
```

Usage settings for Max:

| Setting | Value |
| --- | --- |
| Agents running at once | 3 in total (overrides the role limits above) |
| Strongest model | Planner and Review agent only |
| Sonnet | DevOps, Backend, UI, Test and Security agents |
| Haiku | Triage, PR watcher, Deploy verifier |
| Per agent step | Max 30 turns; max 3 fix loops per error |
| Queue order | Gate replies and questions first, then highest Linear priority |
| Usage limit reached | Scheduler pauses the queue, posts in Slack, resumes after the reset; running work is saved in the handoff notes |

Advertised plan limits assume ordinary, individual use ([source](https://code.claude.com/docs/en/legal-and-compliance)), so MUKIFLOW stays a personal workflow on Max. Before running it 24/7 on company tickets, I confirm with my manager that using my plan is fine; scaling to the team would move to a company account.

## Architecture

One execution brain does all the work: an orchestrator built on the Claude Agent SDK, which runs Claude Code headless. Orca is the cockpit where I watch and chat with agents; Slack carries approvals and questions; Linear holds the record. Grok is not part of the system, because the chatbot cannot reach repos or run tools.

| Agent | Model tier | Job | Output |
| --- | --- | --- | --- |
| Orchestrator | Strong | Routes work, holds the ticket state, calls the other agents | Run log, next step |
| Triage | Cheap | Reads the ticket, finds repos, pulls history from memory | Ticket brief (one page) |
| Planner | Strong | Writes the plan; picks one-agent playbook loop or parallel agents | Plan with tasks and risks |
| Plan reviewer | Strong (or Grok as second opinion) | Attacks the plan: gaps, risk, scope | Review notes |
| Worker(s) | Mid | Code, test, fix in an isolated git worktree | Commits on a feature branch |
| Quality | Mid | Security scan, lint, best practice, current framework docs | Pass/fail report |
| PR watcher | Cheap | Answers review comments, fixes small ones | Replies, small commits |
| Deploy verifier | Cheap | Watches the pipeline, runs Playwright UI smoke tests | Green/red report |

Interfaces for me as PM:

- **Slack (or Teams):** one thread per ticket; Approve / Changes buttons for each gate; only gates, questions and failures ping me.
- **Orca (desktop and mobile):** live view of every running agent in its own pane; I can jump into any session and chat with that agent.
- **Linear:** plans, decisions and outcomes are posted on the ticket as the permanent record.
- **Pixel Agent Desk (optional):** visual office view with token usage, useful for demos.

Why not run Claude Code on Grok models: it needs unofficial proxies and breaks on updates.

### Tool choices

The core is Claude Code plus the Claude Agent SDK, following Anthropic's official agent guidance. Other tools are used only where they add something the core lacks.

| Tool | Use in MUKIFLOW | Decision |
| --- | --- | --- |
| Claude Code + Claude Agent SDK | Orchestrator, all coding agents, hooks, skills, MCP | Core |
| GitHub Actions | Triggers, CI, running headless agents, deploys | Core |
| Linear MCP | Read tickets, post plans and decisions | Core |
| Slack | Approvals, questions, status thread per ticket | Core |
| Orca | Live view and chat with running agents, desktop and phone | Core |
| Pixel Agent Desk | Visual agent office with token analytics | Optional, demos |
| Codex | Independent second-model PR reviewer | Optional, phase 3 |
| [Paperclip](https://github.com/paperclipai/paperclip) | Dashboard, budgets and org chart for many agents | Later, only at 10+ agents |
| Grok, Google Antigravity | Chat or IDE outside the pipeline | Not used |

WhatsApp is ruled out: it needs Meta business verification and message templates, and it moves company data into a personal app. Paperclip brings its own ticket system, so it would duplicate Linear today.

## End-to-end workflow

A ticket moves from Linear to production through 11 steps, and only three of them need me.

> [Diagram: one ticket end to end](architecture.md#4-one-ticket-end-to-end-sequence)

A rejected plan goes back to the planner, and review comments go back to the workers. A failed pipeline or UI check goes to failure triage: simple issues are fixed and retried (at most 3 times), while big issues or missing config come to me with a diagnosis.

## DevOps edition

Agents may plan and apply to dev and staging through the pipeline; only I approve anything that applies to production. The DevOps flow adds a risk score to the plan and infra checks to the quality step.

| Step | DevOps addition |
| --- | --- |
| Triage | Classifies ticket: infra, pipeline, Kubernetes, upgrade, incident, cost |
| Plan | Risk score: environments touched; resources created, changed, destroyed |
| Build | `terraform fmt`, `validate`, `tflint`, `terraform plan` against dev |
| Quality | Checkov or Trivy, gitleaks, conftest policy, Infracost cost difference, hadolint, actionlint, kubeconform |
| PR | Plan output, cost difference and security summary attached |
| Merge | Pipeline applies dev and staging; prod waits for my approval (GitHub protected environment) |
| Verify | Pipeline green, health checks, Playwright smoke, error rate normal for about 15 minutes |
| Failure | Simple: fix or revert PR. Prod or missing config: diagnosis to me |

### Skills

`repo-onboarding` · `terraform-change` · `terraform-module-upgrade` · `k8s-helm-change` · `ci-pipeline-change` · `docker-hardening` · `dependency-upgrade` · `security-review` · `release-verify` · `rollback-and-incident`

### MCP servers

| MCP | Access |
| --- | --- |
| Linear, GitHub, Slack | Read and write |
| Terraform MCP (HashiCorp) | Read: registry, module and provider docs |
| Context7 | Read: current framework docs |
| AWS / Azure / GCP | Read-only credentials |
| Kubernetes | Read-only; prod context blocked |
| Grafana / Datadog / Sentry | Read: metrics and errors after deploy |
| Playwright | UI checks |

### Hooks

| Hook | Does |
| --- | --- |
| PreToolUse (Bash) | Blocks `terraform apply/destroy`, kubectl on prod, push to main, force-push, reading secrets |
| PreToolUse (Edit) | Blocks edits outside the worktree and to `.env` or secret files |
| PostToolUse (Edit on `*.tf`) | Runs `terraform fmt`, `validate`, `tflint` |
| PostToolUse (all) | Appends to the event log for the live view |
| Stop | Agent cannot finish until lint and tests pass |
| SubagentStop | Posts status to the Slack thread and Linear |

Guard hook (exit code 2 blocks the command and tells the agent why):

```bash
#!/usr/bin/env bash
# .mukiflow/hooks/guard.sh
cmd=$(jq -r '.tool_input.command // ""')
if echo "$cmd" | grep -Eq 'terraform (apply|destroy)|kubectl .*(prod)|git push.*(main|--force)|rm -rf /|cat .*\.env'; then
  echo "MUKIFLOW guardrail: needs human approval" >&2
  exit 2
fi
```

Event log hook in `.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [{ "matcher": "Bash", "hooks": [{ "type": "command", "command": ".mukiflow/hooks/guard.sh" }] }],
    "PostToolUse": [{ "matcher": "*", "hooks": [{ "type": "command",
      "command": "jq -c '{t: now, session: .session_id, event: .hook_event_name, tool: .tool_name}' >> .mukiflow/runs/events.jsonl" }] }]
  }
}
```

Credentials: the agent gets a scoped GitHub bot token and read-only cloud access. Only the pipeline applies changes, using OIDC short-lived tokens instead of stored keys.

## How agents talk to me

Slack is where agents ask and I decide; Orca is where I watch them work. Both run on my phone.

> [Mockups: terminal, phone and chat](architecture.md#9-what-you-see)

| Message type | Example | Pings me |
| --- | --- | --- |
| Gate | Plan ready: 5 steps, risk low [Approve] [Changes] | Yes |
| Question | Missing DB_URL in staging. Add it, or skip? | Yes |
| Failure or prod | Prod deploy waiting for you | Yes |
| Progress | Worker 2: tests 4/5, fixing last | No, thread only |

I answer in the ticket's thread, and the orchestrator passes my reply to the right agent. Orca reads the same event log the hooks write, so every running agent, its ticket and its current step are visible live.

## Plugins

Each role gets only the plugins it needs, set in `mukiflow-template` and installed per project with `--scope project`. Anthropic's official marketplace (`claude-plugins-official`) is the default source; community plugins are added only after a measured test.

| Plugin | Roles | What it does | Decision |
| --- | --- | --- | --- |
| [security-guidance](https://code.claude.com/docs/en/security-guidance) (official) | Dev roles, Security | Claude reviews its own edits for vulnerabilities and fixes them in the same session | Core |
| code-review (official) | Review agent | Automated PR review with confidence scoring to cut false positives | Core |
| commit-commands (official) | Dev roles | Commit, push and PR creation | Core |
| LSP plugins, e.g. pyright-lsp (official) | Dev roles | Type checking and code intelligence per language | Per repo language |
| pr-review-toolkit (official) | Review agent | Parallel review subagents | Optional, instead of code-review on large PRs |
| frontend-design (Anthropic verified) | UI dev | UI and UX implementation skill | UI role |
| Claude Security (official) | Security agent | Vulnerability detection and patching, run in the session | Optional deep scan before prod |
| Graphify | Triage, Planner, Dev on large repos | Builds a code knowledge graph; a hook shows the graph before every Glob and Grep | Repos with 100+ files |
| Ponytail | Dev roles | Pushes agents to write less code | Optional; measured saving about 10% |

Install commands:

```bash
/plugin install security-guidance@claude-plugins-official
/plugin install code-review@claude-plugins-official
/plugin install commit-commands@claude-plugins-official

# Graphify (code map)
graphify install
/graphify .

# Ponytail (optional)
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```

Graphify and Graphiti solve different problems: Graphify maps the code (files, functions, imports), so agents stop re-reading files; Graphiti remembers events over time (tickets, incidents). Use Graphify now on large repos and rebuild it from a git hook after merges; add Graphiti only in phase 3.

Token-saving plugins often promise far more than they deliver. In [JetBrains' test of 80 paired tasks](https://blog.jetbrains.com/ai/2026/07/ponytail-skill-claude-tested/), Ponytail cut cost by about 10%, well below its advertised figures. The large savings come from the design itself: model routing, isolated context, prompt caching and short memory indexes. Every plugin is kept only if the run logs show it pays off.

## Pro practices

These turn MUKIFLOW from a personal setup into an engineering system that works on any repo and can prove its value.

### Ship MUKIFLOW as one private plugin

Package the roles (`agents/`), skills, hooks, slash commands and MCP config as one Claude Code plugin in a private marketplace repo. Any repo, any teammate: two commands, and everyone runs the same versioned workflow.

```bash
/plugin marketplace add <your-org>/mukiflow
/plugin install mukiflow@mukiflow --scope project
/mukiflow:init        # runs mukiflow-init + onboarding (Gate 0)
```

Release the plugin with versions and a changelog. Roll a new version out to one repo first, check its run logs, then to all.

### Practices

| Practice | What to do | Why |
| --- | --- | --- |
| Evals for the workflow | Keep 20 past tickets with known good outcomes; replay them headless after every change to a prompt, skill or model | Catches regressions before they hit real tickets |
| Spec first, test first | Planner writes acceptance criteria; the test agent writes failing tests before the dev agent codes | Agents aim at a checkable target, less rework |
| Small PRs | Cap a PR at about 400 changed lines; the planner splits bigger work | Faster review, safer rollback |
| Scripts over prompts | Anything deterministic (setup, lint, scans, dispatch) is a script or hook, never an LLM step | Zero tokens, zero improvising |
| Sandboxed agents | Run agents in containers or devcontainers with a network allowlist | Limits damage from mistakes or prompt injection |
| Handoff notes | Every agent ends with a short note: done, changed, open; the next agent reads only that | Context stays small across long tickets |
| Hard limits in code | Max turns and budget per agent call in the Agent SDK; scheduler enforces per-ticket cost ceiling | No runaway loops |
| Tracing | Export Claude Code OpenTelemetry data to Grafana, one trace per ticket | See where time and tokens go |
| Weekly failure review | Group escalations and rework by cause; fix the skill or rule behind the top cause | The system improves every week |
| PR review in CI | The review agent comments on every PR, including human PRs (runs from the scheduler on the Max plan) | Same review bar for agents and people |

### Metrics for the manager

Report the four DORA metrics before and after MUKIFLOW, next to cost per ticket and my minutes per ticket: deployment frequency, lead time for changes, change failure rate and time to restore service. These are the standard measures of delivery performance, so the gain is easy to compare.

## The .mukiflow folder

Every repo gets a `.mukiflow/` folder copied from one central template repo, so improvements made on one ticket reach every repo. It is listed in `.git/info/exclude`, which hides it from git without touching the team's `.gitignore`.

```
.mukiflow/
  AGENTS.md            # repo rules, always loaded (CLAUDE.md points here)
  playbooks/           # one playbook per ticket (LIN-123.md)
  skills/              # linked skills from the shared library
  hooks/               # guard.sh, post-edit checks, event log
  mcp.json             # MCP servers this repo needs
  memory -> ~/mukiflow-memory/repos/<repo>/   # index.md, architecture, runbook
  runs/                # event log: tokens, cost, time, result
```

Rules for the folder:

- `AGENTS.md` and `memory/index.md` stay short (under about 200 and 50 lines), so they are cheap to load on every run.
- Skills load only when a playbook step names them, never all at once.
- After each ticket, the orchestrator proposes a one-line lesson for `AGENTS.md` or a skill; I approve it with the PR.
- `CLAUDE.md` contains `@AGENTS.md`, so any agent tool reads the same rules.

## Repo onboarding (Gate 0)

A repo the agents have never seen gets an onboarding job before any real ticket, and I approve its result once. Setup is a script, not an AI step, so it is reliable and costs no tokens.

```bash
#!/usr/bin/env bash
# mukiflow-init: run inside a repo
set -e
NAME=$(basename "$PWD")
[ -d .mukiflow ] && { echo "MUKIFLOW already set up"; exit 0; }
cp -r ~/mukiflow-template/.mukiflow .mukiflow
grep -qx '.mukiflow/' .git/info/exclude || echo '.mukiflow/' >> .git/info/exclude
mkdir -p ~/mukiflow-memory/repos/"$NAME"
ln -s ~/mukiflow-memory/repos/"$NAME" .mukiflow/memory
echo "MUKIFLOW ready for $NAME"
```

1. The orchestrator runs `mukiflow-init` when a ticket points to a repo with no `.mukiflow/`.
2. The onboarding agent scans the repo: languages, frameworks, Terraform, Kubernetes, Docker, CI system, tests, deploy path.
3. It writes `index.md` and `AGENTS.md`.
4. It links matching skills from the library (each skill states when it applies, such as "*.tf files exist") and drafts skills for the gaps.
5. **Gate 0:** I approve the onboarding; then tickets can start.

## Skills, playbooks and prompts

Skills are reusable, playbooks are per ticket, and prompts are generated. Nobody hand-writes a prompt per task.

| Layer | What it is | How many | Written by |
| --- | --- | --- | --- |
| AGENTS.md | Repo rules, always loaded | 1 per repo | Onboarding agent, I approve |
| Skill (SKILL.md) | How to do one kind of work | Shared library across repos | Grows over time |
| Playbook | Steps for this ticket, each naming its skill | 1 per ticket | Planner agent |
| Prompt | Instruction for one worker step | Generated per step | Orchestrator |

Example playbook:

```markdown
# LIN-123 Add rate limit to /orders API
1. Read order service  -> skill: explore-codebase
2. Add middleware      -> skill: add-feature
3. Tests               -> skill: write-tests
4. Terraform: WAF rule -> skill: terraform-change (plan only)
5. Verify UI           -> skill: release-verify
Done when: tests green, p95 unchanged, UI smoke passes
```

A new skill is added only when the same kind of work has come up two or three times. After each ticket the agent proposes "new skill" or "update skill X", and I approve it with the PR.

## Memory and token efficiency

Memory lives outside the repos, because `.mukiflow/` is excluded from git and would otherwise be lost on a new machine and invisible to other repos. Agents load a short index first and open detail only when a step needs it.

| Layer | Where | What it holds | When loaded |
| --- | --- | --- | --- |
| Rules and skills | `mukiflow-template` repo, copied into each `.mukiflow/` | AGENTS.md defaults, skill library, hooks, guardrails | Rules every run; skills on demand |
| Repo knowledge | `mukiflow-memory` private repo, `repos/<name>/`, linked into `.mukiflow/memory` | `index.md` (under 50 lines), architecture, traps, runbook | Index every run; rest on demand |
| Ticket history | Linear ticket comments | Plan, decisions, outcome | Only for that ticket or a linked one |
| Cross-repo links | Graphiti knowledge graph (phase 3) | Tickets, repos, incidents over time | Queried by triage only |

Token rules:

1. **Route by model tier.** Cheap model for triage, PR watching and pipeline checks; strong model only for planning, review and hard fixes.
2. **Isolate context.** Each worker runs as a subagent with its own context and returns a summary of at most about 20 lines.
3. **Keep prompts stable.** System prompt, playbook and rules come first and stay the same, so prompt caching applies.
4. **Load on demand.** Skills, framework docs (through Context7) and files are fetched only when a step needs them.
5. **Budget per ticket.** Set a token and cost ceiling; at 80% the orchestrator pauses and asks me.
6. **Stop loops.** After 3 failed fix attempts on the same error, escalate instead of retrying.

Start with plain markdown in `mukiflow-memory` and git history. Add Graphiti only when cross-ticket questions ("did we hit this before in another repo?") become common.

## Guardrails

Agents can never take an irreversible action on their own. Hooks enforce this in code, not just in prompts.

| Action | Agent may | Needs me |
| --- | --- | --- |
| Read code, run tests, lint, scans | Yes | No |
| Commit to a feature branch | Yes | No |
| Push to main, force-push, rewrite history | Never | Blocked |
| Open a PR | After plan approval | Gate 2 |
| Merge and deploy | After PR approval and green checks | Gate 3 |
| `terraform plan` | Yes | No |
| `terraform apply` on prod | Never | Always |
| Add secrets, change config or env vars | Never | Always |
| Delete files outside the task scope | Never | Blocked |

Other controls:

- Agents use a scoped GitHub token and a bot account; they never see production secrets.
- Every action is written to `.mukiflow/runs/`, so there is an audit trail per ticket.
- Text inside tickets, PR comments and web pages is treated as data, not instructions, to block prompt injection.
- A kill switch (one Slack command) pauses all agents.

## Metrics and rollout

The workflow earns more autonomy only when the numbers show it is safe. These are tracked per ticket from `.mukiflow/runs/`:

| Metric | Why it matters |
| --- | --- |
| Lead time: ticket assigned to merged | Main speed gain to show the team |
| My time per ticket (minutes at gates) | Proves the PM role is light |
| Plan approved on first try (%) | Quality of triage and planning |
| PRs merged without rework (%) | Code quality |
| Pipeline green after merge (%) | Deploy safety |
| Tokens and cost per ticket | Efficiency; trend should fall as memory grows |
| Escalations per ticket | How often agents need me |

Rollout:

1. **Phase 1, one repo, read-only.** Triage and plan only, approved in Linear. Exit when 10 plans are approved with few changes.
2. **Phase 2, build and PR.** Workers, quality agents and PR watcher. I merge by hand. Exit after 10–20 clean PRs.
3. **Phase 3, auto-merge and deploy.** Merge after approval, pipeline watch, Playwright checks, auto-fix of simple failures. Add Graphiti memory.
4. **Phase 4, more repos and the team.** Reuse the template repo; share the metrics dashboard with the manager.

