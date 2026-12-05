# How muKIflow works - diagrams

All diagrams are [Mermaid](https://mermaid.js.org); GitHub renders them directly.

- [0. The whole flow with its loops](#0-the-whole-flow-with-its-loops)
- [1. System overview](#1-system-overview)
- [2. How a repo gets connected](#2-how-a-repo-gets-connected-gate-0)
- [3. How tickets are fetched](#3-how-tickets-are-fetched)
- [4. One ticket end to end](#4-one-ticket-end-to-end-sequence)
- [5. How you answer a gate](#5-how-you-answer-a-gate)
- [6. Inside one agent step](#6-inside-one-agent-step)
- [7. Ship, verify and failure handling](#7-ship-verify-and-failure-handling)
- [8. Where files live](#8-where-files-live)
- [9. What you see (terminal, phone, chat)](#9-what-you-see)

## 0. The whole flow with its loops

```mermaid
flowchart TD
  A["Ticket assigned to you<br/>Linear / Jira, label mukiflow - picked up by mukiflow-watch"]
  B["Triage agent<br/>reads the ticket snapshot and repo memory, writes a one-page brief"]
  C["Planner + plan reviewer<br/>playbook: steps, roles, skills, risk, rollback - single or parallel"]
  G1{{"Gate 1: you approve the plan<br/>terminal, mukiflow-approve or ticket comment"}}
  D["Test agent<br/>failing tests first"]
  E["Build in isolated worktrees<br/>specialist agents, OS sandbox, guard hooks"]
  F["Checks + independent reviews<br/>lint, scans, policy, cost diff, then code / security / reliability reviewers"]
  G2{{"Gate 2: you approve opening the PR<br/>plan, checks and cost diff attached"}}
  H["PR watcher<br/>answers review comments, fixes small ones"]
  G3{{"Gate 3: you approve the PR on GitHub"}}
  I["Merge, pipeline, verify<br/>prod waits for your approval - health check + smoke test"]
  K["Close the loop<br/>ticket comment, memory lessons, DORA metrics"]
  X["Failure triage<br/>diagnosis agent: simple / config / big"]
  Y(["You decide<br/>diagnosis + optional revert PR"])
  Z(["Escalate to you<br/>after 3 fix rounds"])

  A --> B --> C --> G1
  G1 -- "changes" --> C
  G1 -- "approve" --> D --> E --> F
  F -- "blockers: fix, max 3 rounds" --> E
  F -- "still failing" --> Z
  F -- "PASS" --> G2 --> H --> G3
  H -- "review fixes" --> H
  G3 --> I
  I -- "green" --> K
  I -- "fails" --> X
  X -- "simple: auto-fix run" --> E
  X -- "config / big" --> Y

  classDef gate fill:#0f2a4a,stroke:#3b82f6,stroke-width:2px,color:#e5e7eb
  classDef fail fill:#2a2108,stroke:#f59e0b,stroke-width:2px,color:#e5e7eb
  classDef human fill:#1f2937,stroke:#9ca3af,color:#e5e7eb
  class G1,G2,G3 gate
  class X fail
  class Y,Z human
```

Loops: a plan you send back goes to the planner; review blockers go back to the builders (max `MUKI_MAX_FIX` rounds, then you); a failed deploy goes to failure triage - simple issues start a fix run (`MUKI_AUTO_FIX=1`), config or big issues come to you.

## 1. System overview

```mermaid
flowchart LR
  subgraph You["You (PM)"]
    T[Terminal / tmux]
    P[Phone: Orca app or ticket comment]
  end
  subgraph Trackers["Tickets"]
    L[Linear]
    J[Jira Cloud]
  end
  subgraph Mac["Your machine"]
    W["mukiflow-watch<br/>scheduler, plain bash"]
    R["mukiflow-run / mukiflow-ship<br/>orchestrator, plain bash"]
    A["Claude Code agents<br/>claude -p, one fresh session per step<br/>OS sandbox + guard hooks"]
    C["Deterministic checks<br/>tflint, checkov, trivy, gitleaks, ..."]
    M[("~/mukiflow-memory<br/>lessons per repo")]
    WT[["git worktree per ticket"]]
  end
  subgraph GH["GitHub"]
    PR[Pull request]
    CI[CI/CD pipeline]
  end
  N[Slack / Teams / macOS notifications]
  L & J -->|assigned + label mukiflow| W
  W --> R
  R --> A
  A --> WT
  R --> C
  A <--> M
  R -->|Gate 2| PR
  PR -->|Gate 3: your approval| CI
  CI --> R
  R --> N --> P
  T -->|"y / n / c"| R
  P -->|"/mukiflow plan y"| L & J
```

Only plain scripts decide the control flow. Agents (the only parts that use tokens) do the steps that need judgment, and never touch production, `main`, secrets or your credentials.

## 2. How a repo gets connected (Gate 0)

```mermaid
flowchart TD
  A["git clone your repo<br/>(or use an existing checkout)"] --> B["cd repo && mukiflow-init"]
  B --> C["Copy .mukiflow/ template<br/>hooks, settings, playbook template"]
  C --> D["Hide from git: .git/info/exclude<br/>(team .gitignore untouched)"]
  D --> E["Link memory:<br/>.mukiflow/memory -> ~/mukiflow-memory/repos/REPO"]
  E --> F["Write sandbox settings<br/>allowed domains + write paths"]
  F --> G["CLAUDE.local.md imports .mukiflow/AGENTS.md<br/>so your own claude sessions follow the same rules"]
  G --> H{"Large repo?"}
  H -- yes --> I["Optional Graphify code map"]
  H -- no --> J
  I --> J["Onboarding agent reads the repo"]
  J --> K["Writes AGENTS.md, verify.sh, memory index"]
  K --> L{{"Gate 0: you review the 3 files once"}}
  L --> M["Add the mapping in config.env:<br/>MUKI_REPOS='ENG=~/code/webapp'"]
  M --> N(["Repo is ready for tickets"])
```

Mapping rules: a ticket goes to the repo of its **Linear team key** or **Jira project key** in `MUKI_REPOS`. A label `repo:<folder>` on the ticket overrides it. An unmapped ticket is marked `no-repo`; a mapped repo without `mukiflow-init` is marked `needs-onboarding`. Nothing runs until you fix it.

## 3. How tickets are fetched

```mermaid
sequenceDiagram
  autonumber
  participant LD as launchd (every few min)
  participant W as mukiflow-watch
  participant TR as Linear GraphQL / Jira REST
  participant FS as ~/mukiflow/state
  participant R as mukiflow-run
  LD->>W: start (or you run mukiflow-watch --once)
  W->>TR: my tickets with label "mukiflow", not done<br/>(Linear assignedIssues, Jira GET /rest/api/3/search/jql)
  TR-->>W: id, title, priority, team/project key, labels
  W->>W: sort by priority (urgent first)
  loop each ticket, up to MUKI_MAX_PARALLEL
    W->>FS: already running or done? skip
    W->>W: key -> repo (MUKI_REPOS or label repo:x)
    alt no repo / not onboarded
      W->>FS: status no-repo / needs-onboarding + notify you
    else ready
      W->>R: nohup mukiflow-run TICKET (unattended)
    end
  end
  W->>W: open PRs -> mukiflow-ship (PR watcher, Gate 3, deploy)
```

Then the run takes a **ticket snapshot**: title, description, links and the latest comments are saved to `.mukiflow/runs/<TICKET>-ticket.md`. Agents read that file, so they never need the tracker API key or an MCP. Without an API key they fall back to the Linear / Atlassian MCP.

## 4. One ticket end to end (sequence)

```mermaid
sequenceDiagram
  autonumber
  actor U as You
  participant R as mukiflow-run
  participant TR as Linear/Jira
  participant AG as Agents (claude -p)
  participant CK as Checks (scripts)
  participant GH as GitHub
  R->>TR: ticket snapshot
  R->>AG: Triage (haiku): one-page brief
  R->>AG: Planner (opus): playbook with steps, roles, skills, risk, rollback
  R->>AG: Plan reviewer (opus): attack and fix the plan
  R->>U: GATE 1: approve the plan? (y / e / c / n)
  U-->>R: y
  R->>R: create worktree + branch mukiflow/TICKET
  R->>AG: Test agent: failing tests first
  R->>AG: Builder(s) with specialist role (parallel groups if independent)
  loop up to MUKI_MAX_FIX rounds
    R->>CK: lint, scans, policy, cost diff (no tokens)
    R->>AG: Reviewer + security / reliability / a11y / API reviewers
    alt blockers
      R->>AG: Builder fixes the findings
    end
  end
  R->>U: GATE 2: open the PR? (y / n)
  U-->>R: y
  R->>GH: push branch, open PR (plan, checks, cost diff attached)
  R->>TR: comment: plan + PR link (optional)
  R->>AG: Memory keeper: lessons + skill proposals
  U->>GH: GATE 3: approve the PR
  Note over R,GH: mukiflow-ship takes over (diagram 7)
```

## 5. How you answer a gate

```mermaid
flowchart LR
  G["Agent waits at a gate<br/>status: waiting-plan / waiting-pr / waiting-budget"] --> N["Notification<br/>Slack / Teams / Mac / ticket comment"]
  N --> A1["Terminal (interactive run):<br/>type y / e / c / n"]
  N --> A2["Any terminal:<br/>mukiflow-approve ENG-123 plan y"]
  N --> A3["Phone, ticket comment:<br/>/mukiflow plan y"]
  A1 & A2 & A3 --> D["Decision file .mukiflow/runs/ENG-123.plan.decision"]
  D --> C["Run continues, gate time logged for the report"]
```

Only **your own** ticket comments count (Linear `isMe`, Jira accountId), and only comments written after the gate opened.

## 6. Inside one agent step

```mermaid
flowchart TD
  S["run_agent ROLE MODEL TOOLS"] --> B{"budget, kill switch,<br/>usage pause, free slot?"}
  B -- wait --> B
  B -- go --> P["System prompt file =<br/>role + specialist + rules"]
  P --> E["Clean environment:<br/>no Linear/Jira/Slack/GitHub tokens,<br/>no cloud MCPs"]
  E --> X["claude -p --model ... --max-turns ...<br/>--allowedTools (only what the role needs)<br/>--settings (sandbox + hooks)"]
  X --> H1["PreToolUse: guard.sh blocks apply, prod, push main, secrets"]
  X --> H2["PostToolUse: format + event log (live view)"]
  X --> H3["Stop: verify.sh must pass before the agent may finish"]
  X --> WD["Watchdog: silent 10 min -> restart once -> escalate"]
  X --> O["JSON result -> runs.jsonl:<br/>role, model, turns, time, cost"]
```

## 7. Ship, verify and failure handling

```mermaid
flowchart TD
  A["mukiflow-ship TICKET"] --> B["PR watcher answers new review comments"]
  B --> C{"Gate 3: PR approved<br/>and checks green?"}
  C -- no --> W["exit 3: waiting"]
  C -- yes --> D{"MUKI_AUTO_MERGE=1?"}
  D -- no --> W2["you merge"] --> E
  D -- yes --> E["merge"]
  E --> F["watch pipeline<br/>(prod waits for your environment approval)"]
  F --> G["health check + monitor + smoke test"]
  G -- pass --> H(["done: ticket comment, memory, DORA log"])
  G -- fail --> I["diagnosis agent: CLASS simple / config / big"]
  I -- "simple + MUKI_AUTO_FIX=1" --> J["new fix ticket run: TICKET-fix"]
  I -- "config / big" --> K["needs you: diagnosis + optional revert PR"]
```

## 8. Where files live

```text
~/mukiflow/                     the kit (setup.sh copies it here)
  bin/  lib/  roles/  rules/  skills/  template/
  config.env                    your settings and keys (private, mode 600)
  local/                        your own roles, skills, rules, checks (kept on update)
  state/                        queue, status per ticket, slots, kill switch
~/mukiflow-memory/              private git repo: lessons per repo + proposals
~/mukiflow-worktrees/<repo>/<ticket>   isolated working copy per ticket
<your repo>/.mukiflow/          hidden from git via .git/info/exclude
  AGENTS.md  verify.sh          written at Gate 0, reviewed by you
  playbooks/<ticket>.md         the plan you approved
  runs/                         brief, ticket snapshot, reviews, events.jsonl, runs.jsonl
  memory -> ~/mukiflow-memory/repos/<repo>
  extensions/                   repo-specific roles, skills, checks
~/.claude/agents/mukiflow-*     role agents for your own claude sessions
~/.claude/skills/mukiflow-*     72 skills
```

## 9. What you see

**Terminal - one ticket**

```text
$ mukiflow-run ENG-123
== 1a. Triage (haiku) reads ENG-123 from Linear
== 1b. Planner (opus)
== 1c. Plan reviewer (opus) attacks the plan
== GATE 1: your approval of the plan
Playbook: .mukiflow/playbooks/ENG-123.md (risk: medium, mode: parallel, 5 steps)
Approve? [y = yes / e = edit file / c = ask for changes / n = stop] y
== 2. Isolated worktree: ~/mukiflow-worktrees/webapp/ENG-123 (branch mukiflow/ENG-123 from main)
== 3a. Test agent (sonnet) writes failing tests first
== 3b. Parallel build: groups A B
== 4.1 Deterministic checks (no tokens)
== 4.1 Reviewer/tester (opus) - separate session
== 4.1 Extra reviewer: security
== GATE 2: your approval to open the PR
Approve? [y = yes / n = stop] y
== 7. Memory keeper (haiku) saves lessons and proposes skill/rule updates
== Done: https://github.com/acme/webapp/pull/42   Next: approve on GitHub (Gate 3), then mukiflow-ship ENG-123
```

**Terminal - what is waiting and what is running**

```text
$ mukiflow-approve
ENG-123  waiting at gate 'plan'  (/Users/you/code/webapp)
    plan: /Users/you/code/webapp/.mukiflow/playbooks/ENG-123.md
    answer: mukiflow-approve ENG-123 plan y | n | c "what to change"

$ mukiflow-status
Agents running: 2 / 3

TICKET         STATUS             REPO           PR
ENG-123        waiting-plan       webapp         -
OPS-7          building           infra          -
PAY-41         pr-open            payments       https://github.com/acme/payments/pull/9

Waiting for you: mukiflow-approve    Live feed: mukiflow-status --live
```

**Phone - notification and ticket comment**

```text
 Slack / Teams                       Linear / Jira comment
 ┌──────────────────────────────┐    ┌───────────────────────────────┐
 │ muKIflow                     │    │ muKIflow                      │
 │ ENG-123 is waiting for you   │    │ **MUKIFLOW plan**             │
 │ at gate 'plan'. risk medium  │    │ 1. add rate limit | backend   │
 │ Reply: mukiflow-approve ...  │    │ 2. WAF rule | devops-dev      │
 └──────────────────────────────┘    │ Reply: /mukiflow plan y|n|c   │
                                     ├───────────────────────────────┤
                                     │ You: /mukiflow plan y         │
                                     └───────────────────────────────┘
```

**Desktop and phone - live view:** open the repo in [Orca](https://github.com/stablyai/orca); every ticket worktree appears as its own pane, and the Orca phone app shows the same.
