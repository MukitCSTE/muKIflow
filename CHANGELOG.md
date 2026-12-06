# Changelog

## 0.4.0

- `mukiflow-connect`: guided, live-checked setup of Claude login, GitHub and the Linear or Jira key; `setup.sh` runs it and offers to install Claude Code with the official installer if it is missing.
- `mukiflow-init --key JUN` connects a repo to its ticket key (no hand-editing of `MUKI_REPOS`); the example config no longer maps sample repos.
- `mukiflow-ticket`: draft a bug / feature / task ticket from a description, with duplicate check against open tickets; the human chooses create new, add to an existing ticket, edit or discard before anything is sent to Linear or Jira. `--list`, `--review`, `--decide` for unattended use.
- Follow-up ticket drafts: the memory keeper drafts tickets for out-of-scope problems found in a run; they wait for your decision (`MUKI_FOLLOWUP_DRAFTS`).
- PR titles always carry the ticket key, with a configurable format (`MUKI_PR_TITLE`, e.g. `[{ticket}] {title}`).
- Gate 1 shows the execution path: single playbook or parallel agents, roles, and the planner's reason. One agent + playbook is the explicit default; the plan reviewer challenges parallel plans.
- Definition of done: 5-10 evidence-based checks per playbook; the reviewer reports PASS / FAIL / UNVERIFIED with evidence; unverified checks are shown at Gate 2; more than 2 failures in the first review stop the run and ask you (`MUKI_REPLAN_FAILS`).
- Ticket status sync over the API: In Progress at Gate 1, In Review at PR, QA at merge, optional Done / Blocked after deploy (`MUKI_STATUS_*`).

## 0.3.0

- Diagrams (`docs/architecture.md`: system, repo connection, ticket fetch, end-to-end sequence, gates, agent step, ship/failure, files, terminal and phone views) and the original design document (`docs/design-doc.md`).
- Open-source ready: `uninstall.sh` (backs up config, keeps memory, cleans repos), getting-started tutorial, design and patterns guide, publishing guide, acknowledgments, code of conduct, citation file, Dependabot for CI actions.

- Jira Cloud as a full ticket source: JQL pickup (`/rest/api/3/search/jql`), plan and PR comments, gate replies by Jira comment.
- Ticket snapshot file for triage, planner and evals: agents no longer need a ticket MCP when an API key is set.
- 20 new skills: Azure (Pipelines, AKS, Entra ID, Monitor/KQL, networking, App Service/Functions), .NET (ASP.NET Core, EF Core, testing), Python (FastAPI, tooling, pytest), SRE (SLOs, runbooks, postmortems, Kubernetes operations), MLOps (model lifecycle, monitoring), AIOps, ticket hygiene.
- New specialists `sre` and `mlops-engineer`; new `reliability` reviewer for infra and deploy changes.
- Jira credentials are removed from agent environments.
- 5 more skills: Microsoft Agent Framework, Microsoft 365 Agents SDK, Microsoft Foundry / Azure OpenAI, Langfuse LLM observability, Terraform on Azure (azurerm, azapi, AVM, AKS).
- Ideas from everything-claude-code and i-have-adhd: performance rule, iterative retrieval (max 3 rounds) in exploration, package-manager detection in onboarding, confidence counts on lessons so `mukiflow-learn` drafts only patterns seen 2+ times, "wins visible" and "no tangents" in the communication rule.
- `azure` tools group: Microsoft Learn MCP, Azure MCP, az CLI. Pipeline agents are denied cloud MCPs that can change live resources (`MUKI_AGENT_DENY_MCP`).

## 0.2.0 - 2026-12-05

Full workflow: auto-pickup, multi-agent build, ship and verify. Extensible without forking.

- **Scheduler** `mukiflow-watch`: Linear pickup by label and priority, team → repo map, ticket and agent limits, one ticket per repo, usage-limit pause, weekly report, launchd service (`--install`).
- **Gates anywhere**: terminal, `mukiflow-approve`, or Linear comments (`/mukiflow plan y`); budget gate at 80% of `MUKI_TICKET_BUDGET`.
- **Pipeline**: triage → plan → plan review → Gate 1 → test-first → single or parallel build (groups in separate worktrees, specialist roles) → deterministic checks → reviewer + extra reviewers (security, accessibility) → fix loop → Gate 2 → PR → memory and proposals.
- **Ship** `mukiflow-ship`: PR watcher for review comments, Gate 3, opt-in merge, pipeline watch (notifies when prod waits for approval), health check, monitoring hook, smoke test (command or Playwright agent), diagnosis with simple / config / big, opt-in fix PR and revert PR.
- **Hooks**: deny lists from files, edits only inside the agent's worktree, Stop hook runs `verify.sh`, terraform fmt/validate/tflint after edits, liveness for the watchdog.
- **Reliability**: global agent slots, watchdog restarts silent agents once, kill switch `mukiflow-stop`, turn caps.
- **Checks**: + trivy, conftest, infracost, helm, kubeconform; drop-in `checks.d`.
- **Extensibility**: `tools.conf` / `tools.local.conf`, `local/` for roles, reviewers, skills, checks, guard rules and notification scripts; per-repo `.mukiflow/extensions/`; `mukiflow-update`.
- **Skills**: 17 (+ repo-onboarding, terraform-module-upgrade, docker-hardening, release-verify, rollback-and-incident, accessibility-check).
- **Integrations**: Teams webhook, Orca install and guide, OpenTelemetry export, Graphify map + rebuild hook linked into worktrees, `CLAUDE.local.md` link to the repo rules.
- **Metrics**: DORA (deploys, lead time, change failure rate), first-try rates, time at gates, usage by role, feature comparison; `mukiflow-eval` regression runs.
- **Plugin**: the repo is a Claude Code plugin marketplace (skills + `/mukiflow:*` commands, incl. verify, doctor, learn).
- **Skills: 44** with a catalog (name + when to use) for the planner: testing (unit, integration, e2e, performance), security (OWASP, threat modeling, supply chain, secrets, authorized security testing, GDPR), languages (.NET, Java/Spring, Python, TypeScript/Node, Go, React, database migrations, API contracts), cloud (Azure, AWS, FinOps), engineering (build fixes, refactoring, ADRs, observability, resilience, i18n).
- **Rules** for every agent (communication, git, testing, security, context), overridable in `local/rules/`.
- **Reviewers**: + API contract reviewer; checks: + `oasdiff` breaking API changes; hook: leftover debug statements.
- **Guard**: offensive security tools always blocked; defensive scans only on `MUKI_PENTEST_TARGETS`.
- `mukiflow-doctor`, `mukiflow-learn` (lessons/history -> draft skills and rules you approve), `mukiflow-eval` pass@k.
- Tool groups `api-tools`, `focus` (i-have-adhd), `ecc` (everything-claude-code).
- **Engineering standard**: senior-engineer rule for every agent; reviewer rewritten to a full code-review standard (functionality, tests, design, complexity, reliability, security, readability, docs, scope); plan review checks simplicity and rollback; playbooks have non-goals, test plan and rollback.
- **Specialists** `ai-engineer`, `data-engineer`; skills llm-feature-engineering, data-pipeline, progressive-delivery (47 total).
- **Security**: agents run in Claude Code's OS sandbox (network allowlist, write limits); MUKIFLOW credentials are removed from agents' environment.
- **Efficiency and reliability**: roles without MCP needs load no MCP tools; `--fallback-model`; optional `--max-budget-usd` per agent; system prompts passed as files.

## 0.1.0 - 2026-12-05

- First version: plan → Gate 1 → build → review loop → Gate 2 → PR, guard hooks, run log and report, 11 skills, setup on a Claude subscription.
