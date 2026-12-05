# Publishing and launching MUKIFLOW

For the maintainer. Takes about 20 minutes.

## 1. Before you publish (check once)

- [ ] You are allowed to publish it: built in your own time, on your own machine, with no company code, tickets, names or secrets in it. If you built it at work, ask your manager first (many employment contracts cover side projects).
- [ ] No secrets: `gitleaks detect --no-git -s .` reports nothing.
- [ ] Tests pass: `tests/e2e.sh` and `shellcheck -S warning setup.sh uninstall.sh bin/* lib/common.sh template/.mukiflow/hooks/*.sh tests/*.sh`.
- [ ] `LICENSE` (MIT) has your name; `ACKNOWLEDGMENTS.md` credits every source of ideas.

## 2. Create the repo and push

```bash
cd ~/src/mukiflow
GH_USER=MukitCSTE
grep -rl 'MukitCSTE/muKIflow' . | xargs sed -i '' "s#MukitCSTE/muKIflow#$GH_USER/mukiflow#g"   # Linux: sed -i without ''
git init -b main
git add -A
git commit -m "MUKIFLOW 0.3.0: human-gated agentic software delivery for Claude Code"
gh repo create muKIflow --public --source . --remote origin --push \
  --description "Human-gated agentic SDLC for Claude Code: ticket -> plan -> you -> build -> review -> you -> ship. Runs on your Claude plan."
git tag v0.3.0 && git push origin v0.3.0
gh release create v0.3.0 --title "MUKIFLOW 0.3.0" --notes-file CHANGELOG.md
```

## 3. Make the repo look professional

```bash
gh repo edit --add-topic claude-code,ai-agents,agentic-workflow,sdlc,devops,sre,mlops,human-in-the-loop,linear,jira,azure,terraform,kubernetes,developer-tools
gh repo edit --enable-discussions --enable-issues
```

In the GitHub web UI:

1. **Settings -> General -> Social preview:** upload a PNG export of `assets/banner.svg` (1280x640).
2. **Settings -> Code security:** enable private vulnerability reporting, Dependabot alerts and secret scanning.
3. **Settings -> Rules -> Rulesets -> New ruleset -> Import a ruleset:** upload [`.github/rulesets/protect-main.json`](../.github/rulesets/protect-main.json). It protects `main`: no deletion or force-push, every PR needs green CI on Ubuntu and macOS plus your approval as code owner ([`.github/CODEOWNERS`](../.github/CODEOWNERS)); repo admins (you) may bypass, so you can still merge your own changes.
4. Pin the repo on your profile.

## 4. Launch posts (edit to your voice)

**LinkedIn**

> I built MUKIFLOW, an open-source workflow that turns a Linear or Jira ticket into a reviewed, tested, deployed change with Claude Code - and stops at three human gates: the plan, the PR and the merge.
>
> Agents plan, write tests first, build in isolated worktrees, run security and infra checks, review each other's work and verify the deploy. I make the decisions.
>
> It follows Anthropic's agent patterns (simple workflows, gates, evaluator loops), runs on a Claude subscription with no API key, and comes with 72 skills for Azure, .NET, Python, Terraform, Kubernetes, SRE and MLOps.
>
> MIT licensed. Feedback and stars welcome: https://github.com/MukitCSTE/muKIflow

**X / Bluesky**

> Agents do the work, you make 3 decisions.
> MUKIFLOW: ticket -> plan -> YOU -> test-first build -> independent reviews -> YOU -> PR -> YOU -> ship + verify. Claude Code, open source, no API key.
> https://github.com/MukitCSTE/muKIflow

**Show HN** (title: `Show HN: MUKIFLOW - human-gated agentic SDLC for Claude Code`)

> Most agent setups either run fully autonomous or not at all. MUKIFLOW is a small bash pipeline around Claude Code that takes a ticket to a shipped change and stops at three gates. Dispatch, checks and limits are plain scripts (no tokens); agents only do the steps that need judgment. It has an end-to-end test suite with stubbed Claude and GitHub, so you can try it without accounts. I would love feedback on the gate design and on which parts should be more or less autonomous.

**Reddit** (r/ClaudeAI, r/ClaudeCode, r/devops, r/commandline, r/sre): the same as Show HN, plus a short screen recording of `mukiflow-run` with the gates. Lead with the terminal angle for r/commandline: "plain bash + git + gh, exit codes, JSON logs, no dashboard".

**dev.to / Hashnode / Medium article** ideas (long-form gets shared and indexed):

1. "I let AI agents handle my ticket backlog - with three human gates" (story + numbers after a few weeks).
2. "Single agent vs parallel agents for coding: what Anthropic's research means in practice" (link docs/patterns.md).
3. "Terraform PRs written by agents: plan, policy, cost diff and rollback in every PR" (DevOps audience).
4. "Bash is enough: building an agent pipeline without a framework" (terminal audience).

**Where else to share:** Claude Code community channels and Discords, awesome-lists (open a PR to *awesome-claude-code* style lists), Product Hunt (developer tools), your LinkedIn with a 30-second video, a lightning talk at a local DevOps / AI meetup.

## 5. What gets stars

1. A 30-60 second GIF or video at the top of the README (record `mukiflow-run` in a demo repo; `vhs` or `asciinema` work well).
2. A one-command try: `tests/e2e.sh` needs no accounts - mention it everywhere.
3. Fast answers to the first issues and PRs, and a "good first issue" label on small tasks.
4. A short write-up of real results (lead time, your minutes per ticket) after a few weeks.
5. Regular small releases with a clear changelog.
