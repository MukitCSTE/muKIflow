# Contributing to MUKIFLOW

Thanks for helping. MUKIFLOW stays small on purpose: a readable bash pipeline with human gates. Changes that keep it simple, safe and measurable are the easiest to merge.

## Before you start

- Open an issue first for anything bigger than a bug fix, so we can agree on the approach.
- New features should come with a reason backed by use: what failed or what took too long without it.

## Development

```bash
git clone https://github.com/MukitCSTE/muKIflow.git && cd mukiflow
tests/e2e.sh                 # full pipeline with stubbed claude and gh, no account needed
shellcheck -S warning setup.sh bin/* template/.mukiflow/hooks/*.sh tests/*.sh
```

Both run in CI on every push and pull request.

## Guidelines

- Bash 3.2 compatible (macOS default). `set -euo pipefail` in scripts.
- Deterministic work (setup, dispatch, checks) belongs in scripts, not prompts.
- Never weaken a guardrail without a test that shows the new behavior.
- Prompts in `roles/` are code: keep them short and explain changes in the PR.
- Update `README.md` and `CHANGELOG.md` when behavior changes.

## Pull requests

- `main` is protected: every PR needs green CI (Ubuntu and macOS) and an approval from the code owner ([CODEOWNERS](.github/CODEOWNERS)). New pushes dismiss earlier approvals.

- One topic per PR, under ~400 changed lines where possible.
- Describe what you changed, why, and how you tested it.
