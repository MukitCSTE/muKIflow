---
name: mukiflow-repo-onboarding
description: Learn an unfamiliar repo quickly and write down its commands, layout, conventions and danger zones for other agents.
---

1. Identify stack and tooling from manifest files (package.json, pyproject, go.mod, *.csproj, Dockerfile, *.tf, Chart.yaml, .github/workflows).
2. Find the real commands: read CI workflow files first; they show how the project is actually built, tested and deployed.
3. Map the top-level folders, one line each. Note generated code and vendored folders agents must not edit.
4. List danger zones: production configs, migrations, secrets handling, deploy scripts.
5. Write only verified facts; mark guesses "unverified". Keep it short enough to load on every run.
