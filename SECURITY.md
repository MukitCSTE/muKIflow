# Security policy

MUKIFLOW runs AI agents that can read and edit code and run shell commands on your machine. Defense in layers: human gates, Claude Code's OS sandbox (network and write allowlists), guard hooks, no MUKIFLOW credentials or cloud MCPs in agent sessions. These reduce risk; they do not remove it.

## Recommendations

- Start with a low-risk repo. Review `template/.mukiflow/hooks/guard.sh` and extend the deny list for your stack.
- Give agents read-only cloud and Kubernetes credentials. Production changes go through your CI/CD with human approval.
- Keep the sandbox on (`MUKI_SANDBOX=1`, the default). For untrusted repositories also run MUKIFLOW in a container or VM.
- Ticket text, files and web content can contain prompt injection. Gates 1 and 2 exist so a human sees the plan and the diff before anything leaves your machine.

## Reporting a vulnerability

Please do not open a public issue. Use GitHub's private vulnerability reporting (Security tab → "Report a vulnerability"). You will get a reply within 7 days.
