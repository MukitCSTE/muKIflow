# Rule: git
- Small commits, each building and passing tests. Message: "<type>(<scope>): <what>" (feat, fix, test, docs, refactor, chore, ci, infra) plus the ticket ID.
- Never push, merge, rebase shared branches, rewrite history or delete branches. The pipeline does that after human gates.
- Never commit secrets, generated build output, local config or large binaries.
