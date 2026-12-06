# Getting started

From zero to your first agent-built PR in about 30 minutes. Every step can be undone with [`uninstall.sh`](#uninstall).

## 1. Prerequisites (5 min)

| You need | Check |
| --- | --- |
| macOS with [Homebrew](https://brew.sh) (Linux works for the pipeline) | `brew --version` |
| [Claude Code](https://code.claude.com) - `setup.sh` offers to install it with the official installer if missing | `claude --version` |
| GitHub CLI, signed in | `gh auth status` |
| `git`, `jq`, `bash` | `jq --version` |
| Tickets in Linear or Jira | - |

MUKIFLOW never uses an API key. If `ANTHROPIC_API_KEY` is set anywhere, remove it: the scripts refuse to run with it, so nothing is billed pay-as-you-go.

## 2. Install (5 min)

```bash
git clone https://github.com/MukitCSTE/muKIflow.git ~/src/mukiflow
bash ~/src/mukiflow/setup.sh --with=devops-tools        # optional groups: azure,jira,orca,slack,ms365,terraform,...
source ~/.zshrc
mukiflow-doctor                                          # tells you what is still missing
```

`setup.sh` copies the kit to `~/mukiflow`, installs the agents and skills into `~/.claude`, the plugins and MCP servers from [`tools.conf`](../tools.conf), and creates a private memory repo at `~/mukiflow-memory`.

## 3. Connect your accounts (5 min)

`setup.sh` asks right away; you can also run it any time:

```bash
mukiflow-connect
```

It checks each login live and only saves what works:

1. **Claude Code** - signs you in with your Claude plan if you are not yet (`claude auth login`).
2. **GitHub** - runs `gh auth login` if needed.
3. **Linear or Jira** - you paste a personal API key; muKIflow tests it and saves it to `~/mukiflow/config.env` (private, mode 600).

Why a key and not only the MCP plugin? The Linear MCP and Atlassian plugin work inside Claude sessions, and `setup.sh` installs them for your own use. But the 24/7 parts - checking for new tickets every 5 minutes, moving statuses, reading your `/mukiflow plan y` replies - are plain scripts that use no AI and no tokens, and scripts talk to Linear and Jira through the API. Agents never see the key.

## 4. Onboard a repo - Gate 0 (5 min)

What happens, step by step: [diagram](architecture.md#2-how-a-repo-gets-connected-gate-0). How tickets reach a repo: [diagram](architecture.md#3-how-tickets-are-fetched).

```bash
cd ~/code/webapp
mukiflow-init --key JUN      # JUN = the Linear team key / Jira project key whose tickets belong to this repo
```

An onboarding agent reads the repo and writes three short files. **Read them once and fix anything wrong** - every future agent relies on them:

- `.mukiflow/AGENTS.md` - stack, exact commands, danger zones, definition of done
- `.mukiflow/verify.sh` - the fast lint + test check an agent must pass before it may finish
- `~/mukiflow-memory/repos/webapp/index.md` - map, traps, suggested skills

Nothing is committed: `.mukiflow/` is hidden through `.git/info/exclude`, so your team's `.gitignore` stays untouched.

## 5. Your first ticket (10 min)

```bash
mukiflow-run ENG-123
```

You will be asked three times:

1. **Gate 1 - plan:** `y` approve, `e` edit the playbook, `c` ask for changes, `n` stop.
2. **Gate 2 - PR:** open the PR or not.
3. **Gate 3 - merge:** approve the PR on GitHub, then `mukiflow-ship ENG-123` merges (if `MUKI_AUTO_MERGE=1`), watches the pipeline and verifies the deploy.

## 6. Let it run in the background

```bash
mukiflow-watch --install     # picks up tickets labeled "mukiflow" every few minutes (macOS launchd)
mukiflow-approve             # what is waiting for you
mukiflow-approve ENG-123 plan y
mukiflow-status --live       # live feed of every agent
mukiflow-stop                # kill switch (mukiflow-stop --resume)
```

From your phone: set `MUKI_TICKET_COMMENTS=1` and answer a gate with a ticket comment such as `/mukiflow plan y`, or watch everything live in the [Orca](https://github.com/stablyai/orca) app (`setup.sh --with=orca`).

## 7. Measure and improve

```bash
mukiflow-report --all        # DORA metrics, quality, your minutes at gates, usage per role
mukiflow-eval ENG-101        # replay a past ticket after changing prompts, skills or models
mukiflow-learn --git 100     # draft new skills from repeated lessons (you approve)
```

## Update

```bash
mukiflow-update              # pulls the latest kit, re-runs setup; config.env, tools.local.conf and local/ are kept
```

## Extend

Add your own roles, reviewers, skills, rules, checks and notifiers under `~/mukiflow/local/` or per repo under `.mukiflow/extensions/`. They are picked up automatically and survive updates. See [Extend it](../README.md#extend-it---add-anything-without-forking).

## Uninstall

```bash
bash ~/mukiflow/uninstall.sh                     # asks first
bash ~/mukiflow/uninstall.sh --repo ~/code/webapp  # also clean a repo
bash ~/mukiflow/uninstall.sh --purge-memory      # also delete the lessons repo
```

It stops the watcher and agents, removes `mukiflow-*` agents and skills, the `~/.zshrc` block and the settings flag, and the kit. Your `config.env`, `tools.local.conf` and `local/` are backed up to `~/mukiflow-backup-<date>/` first. Memory is kept unless you pass `--purge-memory`. Plugins and MCP servers are left alone (you may use them elsewhere); the exact removal commands are printed.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `ANTHROPIC_API_KEY is set` | Remove it from your shell profile, open a new terminal |
| No playbook written | Check the ticket API key in `config.env`, or `claude` -> `/mcp` |
| Agent blocked by the guard | Read the reason in the run log; extend `local/guard-deny.txt` / `sandbox-domains.txt` only if it is safe |
| Build cannot run in the sandbox | Add the domain to `~/mukiflow/local/sandbox-domains.txt`; last resort `MUKI_SANDBOX=0` |
| Usage limit reached | MUKIFLOW pauses and resumes after the reset; nothing to do |
| Anything else | `mukiflow-doctor` |
