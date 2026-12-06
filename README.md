<div align="center">

<img src="assets/banner.svg" alt="muKIflow" width="100%">

# muKIflow

**KI that ships. You decide.** Human-gated agentic SDLC for Claude Code.
Ticket → triage → plan → plan review → **you** → test-first build → independent reviews → **you** → PR → **you** → ship → verify.
Agents do the work; you make three decisions.


[![CI](https://github.com/MukitCSTE/muKIflow/actions/workflows/ci.yml/badge.svg)](https://github.com/MukitCSTE/muKIflow/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Shell](https://img.shields.io/badge/made%20with-bash-1f425f.svg)
![Claude Code](https://img.shields.io/badge/runs%20on-Claude%20Code-d97757.svg)
![Tests](https://img.shields.io/badge/e2e%20tests-153%20passing-brightgreen.svg)

[Getting started](docs/getting-started.md) · [Diagrams](docs/architecture.md) · [Design doc](docs/design-doc.md) · [Patterns](docs/patterns.md) · [Commands](#commands) · [Extend](#extend-it---add-anything-without-forking) · [Uninstall](docs/getting-started.md#uninstall)

</div>

---

Most agent setups either run fully autonomous (and you review a mystery diff) or not at all. MUKIFLOW is a small, auditable bash pipeline around [Claude Code](https://code.claude.com) that turns a Linear or Jira ticket into a reviewed, tested, shipped change, and **stops at three human gates**: the plan, the PR, and the merge.

```
$ mukiflow-run ENG-123
== 1a. Triage (haiku) reads ENG-123 from Linear
== 1b. Planner (opus)                       -> playbook: risk medium, mode parallel, 5 steps
== 1c. Plan reviewer (opus) attacks the plan
== GATE 1: your approval of the plan        [y / e / c / n]
== 3a. Test agent writes failing tests first
== 3b. Parallel build: groups A B           -> devops-dev, ui-dev in separate worktrees
== 4.1 Deterministic checks (no tokens)     -> tflint PASS, checkov PASS, gitleaks PASS
== 4.1 Reviewer + security + accessibility  -> VERDICT: PASS
== GATE 2: your approval to open the PR     [y / n]
https://github.com/acme/webapp/pull/42        -> approve on GitHub = GATE 3, then mukiflow-ship
```

## Why MUKIFLOW

- **You stay in charge.** Three gates - plan, PR, merge - and an autonomy slider you move with explicit settings. Inspired by Karpathy's "keep the AI on a leash" and Anthropic's agent patterns ([why](docs/patterns.md)).
- **Senior-engineer output.** Test-first, least code, independent reviewers for code, security, reliability, accessibility and API contracts, deterministic scans before any LLM review.
- **Cheap and predictable.** Plain scripts for dispatch, checks and limits (zero tokens), model routing, fresh context per step. Runs on your Claude plan - no API key, no surprise bill.
- **Fits real teams.** Linear and Jira, GitHub, Azure, Terraform, Kubernetes, Slack/Teams, 72 skills for .NET, Python, SRE, MLOps and more.
- **Yours to extend.** Add roles, reviewers, skills, rules, checks and tools without forking. Uninstall cleanly with one command.
- **Proven by tests.** `tests/e2e.sh` runs the whole system with stubbed Claude, GitHub, Linear and Jira - try it without any account.

## Why the name: mu**KI**flow

**KI** is German for AI: *Künstliche Intelligenz*. muKIflow is "Mukit's flow" with the KI built in - an AI workflow made in Frankfurt, where the human still decides. Commands are lowercase: `mukiflow-run`, `mukiflow-watch`, ...

## How it works in one picture

<p align="center"><img src="assets/workflow.svg" alt="muKIflow workflow: ticket, triage, plan, Gate 1, tests first, build, checks and reviews with a fix loop, Gate 2, PR watcher, Gate 3, deploy and verify with failure triage and auto-fix, close the loop" width="760"></p>

More diagrams - how tickets are fetched, how a repo is connected, the full sequence, the agent sandbox, terminal and phone views: [docs/architecture.md](docs/architecture.md).

## Built for developers who live in the terminal

No new app, no dashboard to babysit, no vendor platform. muKIflow is a set of small shell commands on top of tools you already use: `git`, `gh`, `claude`, `jq`.

| Your day without it | With muKIflow |
| --- | --- |
| Read the ticket, hunt for the right files, write a plan in your head | `mukiflow-run ENG-123` - read a one-page plan, press `y` |
| Write the code, then remember to write tests | Tests are written first, then the code, in an isolated worktree - your working copy stays untouched |
| Run lint, tflint, checkov, gitleaks... or forget one | Every check runs automatically before any AI review, at zero token cost |
| Ask a colleague to review, wait a day | Independent AI reviewers (code, security, reliability, a11y, API) before a human ever sees it |
| Context-switch to babysit CI and the deploy | `mukiflow-ship` watches the pipeline, health checks and smoke tests, and only pings you on failure |
| Answer PR nitpicks one by one | The PR watcher fixes small comments and replies |

**Why terminal people like it**

- **Unix-style:** one command per job, exit codes you can script (`0` done, `2` needs you, `3` waiting, `4` stopped), JSON logs in `.mukiflow/runs/runs.jsonl` for `jq`.
- **Works where you work:** run it in tmux, over SSH, from cron or launchd; answer gates from the terminal, `mukiflow-approve`, or a ticket comment from your phone.
- **Nothing hidden:** every agent prompt, rule and skill is a plain Markdown file you can read, diff and change. No telemetry.
- **Safe by default:** your shell, your repo, but agents run in an OS sandbox, never touch `main`, prod, secrets or your credentials; `mukiflow-stop` kills everything instantly.
- **Your editor, your tools:** it never opens an IDE or replaces one. Review the diff with `git`, `gh pr diff`, or whatever you like.
- **Try it in 60 seconds, no accounts:** `git clone https://github.com/MukitCSTE/muKIflow && cd muKIflow && tests/e2e.sh` runs the whole pipeline with stubbed Claude, GitHub, Linear and Jira.

**Who it is for**

| You are | You get |
| --- | --- |
| A developer with a ticket backlog | Routine tickets done to a reviewed PR while you focus on the hard ones |
| DevOps / SRE / platform engineer | Terraform, Kubernetes, pipeline and Azure changes with plan output, policy, cost diff and a rollback in every PR |
| Tech lead | One engineering standard for agents and humans, DORA metrics before and after |
| Open-source maintainer | Agents that follow `AGENTS.md`, small PRs, and a review bar you control |

## What it does

| Stage | Who | How |
| --- | --- | --- |
| Pick up tickets | `mukiflow-watch` (plain code) | Linear or Jira tickets assigned to you with label `mukiflow` (Jira: `MUKI_JQL`), by priority; team / project key → repo map |
| Triage | Haiku | One-page brief: type, areas, past lessons |
| Plan | Opus | Playbook: risk, single/parallel, steps with **role, skill, group, verify** |
| Plan review | Opus | Attacks and fixes the plan, checks role choices |
| **Gate 1** | **You** | Terminal, `mukiflow-approve`, or a ticket comment `/mukiflow plan y` (Linear or Jira) |
| Test-first | Sonnet | Failing tests for every acceptance criterion |
| Build | Sonnet + specialist role | Single session, or parallel groups in separate git worktrees, merged after |
| Checks | Scripts, no tokens | tflint, checkov, trivy, conftest, infracost, hadolint, actionlint, kubeconform, helm, gitleaks + yours |
| Reviews | Opus + extra reviewers | Reviewer always; security / accessibility / yours when files or risk match; fix loop max 3 |
| **Gate 2** | **You** | Open the PR |
| PR watcher | Sonnet | Handles human review comments, small fixes, replies |
| **Gate 3** | **You** | Approve the PR on GitHub |
| Ship | Scripts + agents | Merge (opt-in), watch pipeline (prod waits for your GitHub environment approval), health check, smoke test |
| Failure | Diagnosis agent | simple → fix PR (opt-in), config / big → you, revert PR prepared (opt-in) |
| Memory | Haiku | Lessons into the repo memory; proposals for new skills and rules |

Everything is logged; `mukiflow-report` shows DORA metrics, quality, your time at gates, usage per role, and a with/without comparison for Graphify, Ponytail and test-first.

## Engineering standard

Every agent works to one standard, written as rules you can read and override (`rules/`):

- **Senior engineer:** least code that fully solves the task, no speculative abstractions or unneeded dependencies, reuse what the repo has, clear names, no dead or debug code.
- **Reliable:** explicit error handling, timeouts, safe retries, reversible changes (migrations, flags, IaC), a rollback in every plan.
- **Secure by default:** validation, authorization, least privilege, no secrets in code, logs or prompts - even when the ticket does not mention security.
- **Reviewed like at a top engineering org:** the reviewer checks functionality, tests, design, complexity (over-engineering is a finding), reliability, security, readability, docs and scope, and approves only changes that improve the codebase.
- **Clear communication:** action first, numbered steps, one next step.

## Quick start

**Requirements:** macOS + [Homebrew](https://brew.sh), [Claude Code](https://code.claude.com) signed in with a Claude plan, GitHub, tickets in Linear (or Jira). Linux should work for the pipeline (`setup.sh` uses Homebrew).

```bash
git clone https://github.com/MukitCSTE/muKIflow.git ~/src/mukiflow
bash ~/src/mukiflow/setup.sh --with=devops-tools   # optional groups: azure,jira,orca,slack,ms365,terraform,...
source ~/.zshrc
mukiflow-connect   # Claude login, GitHub, Linear or Jira key - checked live (setup.sh runs it for you)
```

One ticket by hand:

```bash
cd ~/code/your-repo
mukiflow-init --key JUN # Gate 0: onboarding writes .mukiflow/AGENTS.md, verify.sh, memory - review them once; JUN tickets go to this repo
mukiflow-run ENG-123
```

24/7 auto-pickup: set `LINEAR_API_KEY` (or the Jira keys) in `~/mukiflow/config.env`, connect each repo with `mukiflow-init --key JUN`, then:

```bash
mukiflow-watch --install    # launchd service; label tickets "mukiflow" to hand them over
mukiflow-approve            # what is waiting for you
mukiflow-status --live      # live feed of every agent's tool calls
```

## Commands

| Command | Does |
| --- | --- |
| `mukiflow-connect` | Guided logins: Claude, GitHub, Linear or Jira key - each checked live before it is saved |
| `mukiflow-init` | Set up a repo (hidden from git), onboarding (Gate 0), optional Graphify map |
| `mukiflow-run <ID>` | One ticket end to end, up to the PR |
| `mukiflow-ship <ID>` | PR watcher, Gate 3, merge, pipeline, health, smoke, diagnosis |
| `mukiflow-watch` | Scheduler: pickup, queue, limits, shipping, weekly report (`--install` for 24/7) |
| `mukiflow-approve` | List or answer gates (`plan`, `pr`, `budget`) |
| `mukiflow-status` | Tickets, agents, pause state; `--live` feed |
| `mukiflow-report` | DORA, quality, usage, feature comparison; `--all`, `--notify` |
| `mukiflow-eval` | Replay past tickets to catch regressions after prompt/model/plugin changes |
| `mukiflow-checks` | The deterministic checks on their own |
| `mukiflow-doctor` | Health check: logins, tools, MCP load, config, repos |
| `mukiflow-ticket "<description>"` | Draft a bug / feature / task ticket from a sentence, check open tickets for duplicates; **you** choose: create new, add to an existing ticket, edit or discard. Nothing reaches Linear or Jira before that. `--list`, `--review`, `--decide` |
| `mukiflow-learn` | Draft new skills and rules from repeated lessons (`--git N` mines history); you approve |
| `mukiflow-stop` | Kill switch (`--resume`) |
| `mukiflow-update` | Pull the latest kit and re-run setup; your files are kept |

Inside Claude Code (plugin): `/mukiflow:status`, `/mukiflow:approve`, `/mukiflow:report`, `/mukiflow:plan`, `/mukiflow:verify`, `/mukiflow:doctor`, `/mukiflow:learn`.

## One agent, many playbooks - multi-agent only when it pays

Most "agent teams" are a mesh of agents passing context to each other: expensive, hard to debug, hard to review. muKIflow does the opposite by default: **one agent per step, one playbook per ticket**, and reusable skills as the toolbox.

| | One agent + playbook (default) | Multiple agents in parallel (exception) |
| --- | --- | --- |
| How | One builder runs the playbook steps in order in one session, loading the skill each step names | 2-3 builders run independent groups in separate git worktrees, merged after |
| Token cost | ~1x | ~2-3x and more coordination |
| Context | One coherent context, nothing lost in hand-offs | Each agent sees only its slice |
| Review | One diff that tells one story | Several diffs merged; conflicts possible |
| Use when | Steps depend on each other or touch the same files - **most tickets** | Parts are truly independent, touch different files, each is substantial, and wall-clock time matters (e.g. Terraform module + UI banner + runbook) |
| Examples | Endpoint + test + docs; bug fix; dependency upgrade | Infra change and frontend change in one ticket |

**How muKIflow decides**

1. **Planner** writes `mode: single` unless parallel clearly earns its cost, and must give a reason: `mode: parallel - infra and UI are independent`.
2. **Plan reviewer** (a separate agent) challenges it: if the groups share files or are small, it switches the plan back to single.
3. **Gate 1 - you** see the execution path before any code: `single playbook: 1 builder in order, roles: backend-dev` or `parallel: 2 agents in separate worktrees (groups A B), roles: devops-dev ui-dev - <reason>`. Answer `c "do it as one agent"` to change it.
4. **Gate 2 - you** see whether the result needs a split: the reviewer flags a PR that grew too big, and follow-up work becomes a ticket draft instead of a bigger PR.

Where multiple agents are always used: **independent reviewers** (code, security, reliability, accessibility, API contract). Judging is naturally parallel, and no agent grades its own work.

**Definition of done with evidence.** Every playbook has 5-10 checks specific to the ticket ("`npm test -- orders` passes", "GET /orders returns 429 after 100 requests"), never vague words. The reviewer reports each one as `PASS`, `FAIL` or `UNVERIFIED` with the evidence it used, never silently passing what it could not check. Unverified checks are shown to you at Gate 2. If more than two checks fail in the first review, muKIflow stops and asks you - the plan is probably wrong, so patching the code would hide the real problem.

**Why this is the professional default** - from Anthropic's engineering guidance:

- Start with the simplest solution and add complexity only when it demonstrably improves results - most successful agent systems use simple, composable patterns, not complex frameworks ([Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)).
- Multi-agent systems shine for breadth-first work with many independent directions, cost several times more tokens, and most coding tasks have fewer truly parallelizable parts than research ([How we built our multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system)).
- Keep each agent's context small and high-signal; hand off through structured files, not long chat histories ([Effective context engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents), [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)).
- Package expertise as skills that load on demand instead of building a new agent per task ([Agent Skills](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills)).
- Separate the agent doing the work from the agent judging it ([Harness design for long-running application development](https://www.anthropic.com/engineering/harness-design-long-running-apps)).

More detail and the full pattern map: [docs/patterns.md](docs/patterns.md).

## Ticket status follows the work

| Moment | Linear / Jira status (configurable) |
| --- | --- |
| You approve the plan (Gate 1) | **In Progress** (`MUKI_STATUS_START`) |
| PR opened (Gate 2) | **In Review** (`MUKI_STATUS_REVIEW`) |
| PR merged (Gate 3) | **QA** (`MUKI_STATUS_MERGED`) |
| Deploy verified | optional, e.g. **Done** (`MUKI_STATUS_DONE`) |
| Deploy failed | optional, e.g. **Blocked** (`MUKI_STATUS_FAILED`) |

Names must match your board's columns; set one to `""` to skip it, or `MUKI_TICKET_STATUS=0` to turn syncing off. Changes are logged in `~/mukiflow/state/ticket-status.log`.

**How muKIflow talks to Linear and Jira:**

| Way | Used for | Why |
| --- | --- | --- |
| **API** with your personal key (`config.env`) | Pickup, ticket snapshot, comments, gate replies, status moves, creating approved tickets | Reliable, fast, testable, no tokens; agents never see the key |
| **MCP** (Linear MCP in core, Atlassian plugin in `--with=jira`) | Your own Claude sessions; agents' fallback when no key is set | Convenient for chatting about tickets |
| **Browser automation** | Not used for tickets | Breaks when the UI changes, needs a logged-in browser and acts on live systems - the API does the same job safely |

## Tickets in, tickets out - always your decision

**PR titles carry the ticket key**, in your team's format: `MUKI_PR_TITLE="{ticket} {title}"` (default) gives `JUN-123 Add rate limit`; `"[{ticket}] {title}"`, `"{ticket}: {title}"` or `"feat({ticket}): {title}"` work too. Branches (`mukiflow/JUN-123`) and commits carry the key, so Linear and Jira link the PR automatically.

**You see the execution path at Gate 1**, before any code: `single playbook: 1 builder in order, roles: backend-dev` or `parallel: 2 agents in separate worktrees (groups A B), roles: devops-dev ui-dev - infra and UI are independent`. The planner gives the reason; you can send it back if you disagree.

**New tickets are drafted, never created behind your back:**

```text
$ mukiflow-ticket "Login button does nothing on Safari"
Type:   bug
Title:  Login button does nothing on Safari
## Steps to reproduce ... ## Expected ... ## Actual ... ## Suspected area: web/src/auth/LoginButton.tsx
Related open tickets:
  - JUN-7 Login broken (same area)
Suggestion: update JUN-7 - looks like the same problem
Create new [c] / add to existing ticket [u KEY] / edit [e] / discard [n] / later [l]? u JUN-7
Added to JUN-7 as a comment.
```

Agents also draft **follow-up tickets** for out-of-scope problems they notice during a run (max 3, `MUKI_FOLLOWUP_DRAFTS=1`). They wait in `mukiflow-ticket --review` and `mukiflow-approve` until you decide.

## Extend it - add anything without forking

Your additions live in `~/mukiflow/local/` and `tools.local.conf`; `mukiflow-update` never touches them. Per-repo additions live in `<repo>/.mukiflow/extensions/`. Later wins: core < local < repo.

| Add | Where | Picked up by |
| --- | --- | --- |
| A tool, plugin, MCP server, app | one line in `tools.local.conf` (`core plugin my-plugin@my-marketplace`) | `setup.sh` / `mukiflow-update` |
| A specialist role (e.g. `data-dev`) | `local/roles/specialists/data-dev.md` | Planner sees it in its role list automatically |
| A reviewer (e.g. performance) | `local/roles/reviewers/perf.md` with `applies-files:` / `applies-risk:` / `model:` header | Review stage, when it applies |
| A skill | `local/skills/<name>/SKILL.md` | Installed as `mukiflow-<name>`, offered to the planner |
| A check (e.g. `npm audit`) | executable `local/checks.d/npm-audit.sh` | `mukiflow-checks`, results go to reviewers and the PR |
| A guard rule | regex line in `local/guard-deny.txt` | Bash guard hook, every agent |
| A rule every agent follows | `local/rules/<name>.md` (same name overrides a built-in rule) | Appended to every agent's instructions |
| A notification channel | executable `local/notify.d/telegram.sh` (gets the message as `$1`) | Every notification |

Built-in channels: Slack webhook, Teams webhook (Workflows), macOS notifications.

## Built-in library

**Roles:** triage, planner, plan reviewer, test agent, builder, reviewer, PR watcher, diagnosis, smoke tester, memory keeper. Specialists: `backend-dev`, `ui-dev`, `devops-dev`, `sre`, `mlops-engineer`, `ai-engineer`, `data-engineer`. Reviewers (run when files or risk match): `security`, `reliability`, `accessibility`, `api-contract`.

**Rules for every agent:** engineering (senior standard), communication, git workflow, testing, security, performance, context and tokens.

**Skills (72)** - only names and one-line descriptions sit in the planner's catalog; full text loads when a step uses it:

| Area | Skills |
| --- | --- |
| Engineering | explore-codebase, repo-onboarding, add-feature, fix-bug, build-error-fix, refactor-cleanup, dependency-upgrade, update-docs, architecture-decision, observability, resilience, i18n |
| AI & data | llm-feature-engineering, microsoft-agent-framework, m365-agents-sdk, microsoft-foundry-openai, langfuse-llm-observability, data-pipeline |
| Testing | write-tests, unit-testing, integration-testing, e2e-playwright, performance-testing |
| Languages & frameworks | dotnet, java-spring, python, typescript-node, go, react-frontend, database-migrations, api-contract-change |
| UI | ui-change, accessibility-check |
| Security | security-review, owasp-secure-coding, threat-modeling, supply-chain-security, secrets-management, authorized-security-testing, gdpr-privacy |
| DevOps & cloud | terraform-change, terraform-module-upgrade, k8s-helm-change, ci-pipeline-change, docker-hardening, progressive-delivery, azure-infra, aws-infra, finops-cost, release-verify, rollback-and-incident |
| Azure | terraform-azure, azure-pipelines, azure-aks, azure-entra-identity, azure-monitor-kql, azure-networking-security, azure-app-service-functions |
| .NET & Python | dotnet-aspnetcore-api, dotnet-efcore, dotnet-testing, python-fastapi, python-quality-tooling, python-testing-pytest |
| SRE, MLOps, AIOps | sre-slo, runbook-writing, postmortem, kubernetes-operations, mlops-model-lifecycle, model-monitoring, aiops-incident-automation |
| Tickets | ticket-hygiene (Jira and Linear) |

Security testing is defensive only: passive scans (ZAP baseline, headers, TLS, auth checks) against your own staging URLs in `MUKI_PENTEST_TARGETS`. Offensive tools (sqlmap, hydra, metasploit, aggressive nmap, full ZAP attack scans) are blocked by the guard.

**Tools (`tools.conf`):** core = Linear + Playwright MCP, official plugins github, context7, security-guidance, code-review, commit-commands, claude-md-management, frontend-design, plus [Ponytail](https://github.com/dietrichgebert/ponytail) and [Graphify](https://github.com/Graphify-Labs/graphify). Groups: `azure` (Microsoft Learn MCP, Azure MCP, az CLI), `orca`, `jira`, `gitlab`, `slack`, `ms365`, `terraform`, `sentry`, `devops-tools`, `api-tools`, `review-extra`, `focus` ([i-have-adhd](https://github.com/ayghri/i-have-adhd) for your own sessions), `ecc` ([everything-claude-code](https://github.com/affaan-m/everything-claude-code), large), and `--lsp=`.

**Cloud MCPs stay out of the pipeline:** agents never get the Azure, Azure DevOps or Microsoft 365 MCP tools (`MUKI_AGENT_DENY_MCP`), because those can change live resources. Use them in your own sessions; agents use the read-only Microsoft Learn docs MCP.

**Tickets without MCP:** with an API key set (`LINEAR_API_KEY`, or `JIRA_BASE_URL` + `JIRA_EMAIL` + `JIRA_API_TOKEN`), MUKIFLOW saves a ticket snapshot (description, links, recent comments) to a file for the agents, so they need no ticket MCP and never see the key. Without a key, agents use the Linear or Atlassian MCP.

## Token and memory efficiency

- **Model routing:** Haiku for triage, memory and smoke; Sonnet to build; Opus only to plan and review.
- **Fresh context per role**, handoff notes of at most 20 lines, 30 turns per step, 3 fix rounds, then escalation.
- **Memory outside the repos** (`~/mukiflow-memory`, a private git repo): a short index per repo loaded every run; lessons added after each PR.
- **Graphify** map on big repos, linked into every worktree, rebuilt by a git hook; **Ponytail** for less code; **skills on demand**.
- **Usage guard:** max agents at once (default 3), per-ticket budget alarm at 80%, optional hard cap per agent run (`--max-budget-usd`), automatic pause and resume on plan limits, fallback model when the primary is overloaded.
- **Only the tools a role needs:** roles that need no ticket, browser or docs tools run without any MCP tools in context.
- **Measure, then keep:** `mukiflow-report` compares runs with and without each feature.

## Safety model

| Agents can | Agents cannot (blocked in code) |
| --- | --- |
| Read code, run tests, linters, `terraform plan` | `git push`, history rewrites, `gh pr merge` |
| Edit inside their own worktree, commit | Edit outside their worktree; read `.env`, keys, secrets, tfstate |
| Read tickets via MCP | `terraform apply/destroy`, `helm install/upgrade`, `kubectl` changes on prod, cloud create/delete |
| | Finish while `verify.sh` fails (Stop hook) |

Agents' shell commands run in **Claude Code's OS sandbox** (Seatbelt on macOS, bubblewrap on Linux): network limited to package registries and GitHub (`sandbox-domains.txt`, extensible), writes limited to the worktree, the repo's git data and build caches. Agents never receive MUKIFLOW's own credentials (Linear/Jira keys, webhooks). Turn the sandbox off with `MUKI_SANDBOX=0` only if your build cannot run inside it.

Only the scripts push, and only after Gate 2. Merging happens after Gate 3 (your GitHub approval) and only with `MUKI_AUTO_MERGE=1`. Production deploys stay behind your GitHub protected environment. Ticket text, comments and web pages are treated as data. The hooks are a safety net, not a sandbox: for untrusted repos run agents in a container. See [SECURITY.md](SECURITY.md).

## Runs on your Claude subscription

The scripts refuse to start if `ANTHROPIC_API_KEY` is set, so nothing is billed pay-as-you-go by accident. Plan usage limits assume ordinary individual use; for team-wide 24/7 automation use a team account. `cost_usd` in reports is the notional API price Claude Code prints - a usage meter, not a bill.

## Orca: watch from desktop and phone

`setup.sh --with=orca` installs [Orca](https://github.com/stablyai/orca). Open your repo in Orca and show the MUKIFLOW worktrees (they live in `~/mukiflow-worktrees`; Orca lists them under **Non-Orca worktrees** → **Show**). Run `mukiflow-watch` or `mukiflow-status --live` in an Orca terminal and pair the Orca phone app to follow along and answer from anywhere.

## Configuration

All settings are in `~/mukiflow/config.env` (created by setup, see [`config.env.example`](config.env.example)); any value can be overridden per run as an environment variable. Highlights: `MUKI_REPOS`, `MUKI_LABEL`, `MUKI_MAX_PARALLEL`, `MUKI_MAX_AGENTS`, `MUKI_MODEL_*`, `MUKI_TEST_FIRST`, `MUKI_TICKET_BUDGET`, `MUKI_AUTO_MERGE`, `MUKI_HEALTH_URL`, `MUKI_SMOKE_CMD`/`URL`, `MUKI_AUTO_FIX`, `MUKI_AUTO_REVERT`, `SLACK_WEBHOOK_URL`, `TEAMS_WEBHOOK_URL`, `MUKI_OTEL_ENDPOINT`.

Full walkthrough: [docs/getting-started.md](docs/getting-started.md). Remove everything again with `bash ~/mukiflow/uninstall.sh` (config backed up, memory kept).

## Ideas borrowed (thank you)

- [everything-claude-code](https://github.com/affaan-m/everything-claude-code): build-error, refactor and e2e skills, debug-statement hook, verification command, keeping MCP servers few, learning skills from history, pass@k evals.
- [i-have-adhd](https://github.com/ayghri/i-have-adhd): the communication rule - action first, numbered steps, one next step, short lists.
- [Accord](https://aion0-website.pages.dev/accord): contract-first thinking - the API contract reviewer and `oasdiff` breaking-change check.

Full list, including the research and talks behind the design: [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md).

## Patterns it follows

A predefined workflow with gates, routing, orchestrator-workers and evaluator-optimizer loops, as in Anthropic's [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents); a planner / builder / evaluator split with structured handoffs as in their [long-running harness work](https://www.anthropic.com/engineering/harness-design-long-running-apps); one builder by default and parallel agents only for independent work, as their [multi-agent research post](https://www.anthropic.com/engineering/multi-agent-research-system) advises for coding; partial autonomy with human verification, as in Karpathy's *Software Is Changing (Again)*. When to use a single playbook, parallel groups or multiple agents: [docs/patterns.md](docs/patterns.md).

## Contributing

Issues and PRs welcome - see [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md). `tests/e2e.sh` runs the whole system with stubbed `claude`, `gh`, Linear and Jira: no accounts needed.

## License

[MIT](LICENSE) © 2026 MD Mukit Khan. Use it, change it, ship it - commercially too; keep the copyright notice. Optional tools that `setup.sh` installs keep their own licenses.

MUKIFLOW is an independent project, not affiliated with or endorsed by Anthropic, Linear, GitHub, Atlassian, Slack, Microsoft or Stably. Claude and Claude Code are trademarks of Anthropic. If MUKIFLOW helps you, a star helps others find it.
