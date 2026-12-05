# Acknowledgments

MUKIFLOW stands on the work of others. Thank you.

## Ideas and guidance

| Source | What MUKIFLOW learned from it |
| --- | --- |
| Anthropic Engineering: [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents) | Workflows vs agents; prompt chaining with gates, routing, orchestrator-workers, evaluator-optimizer; start simple |
| Anthropic Engineering: [How we built our multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system) | When parallel agents pay off, and why most coding work stays single-agent |
| Anthropic Engineering: [Effective context engineering for AI agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) | Fresh, minimal context per step; handoff notes; tools only where needed |
| Anthropic Engineering: [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) and [Harness design for long-running application development](https://www.anthropic.com/engineering/harness-design-long-running-apps) | Structured artifacts between sessions; planner / generator / evaluator separation |
| Anthropic Engineering: [Equipping agents for the real world with Agent Skills](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills) | Skills with progressive disclosure |
| Anthropic Engineering: [Beyond permission prompts](https://www.anthropic.com/engineering/claude-code-sandboxing) | OS-level sandbox with network and filesystem boundaries |
| [Claude Code best practices](https://code.claude.com/docs/en/best-practices) | Explore -> plan -> code -> verify; CLAUDE.md / AGENTS.md; hooks for checks |
| Andrej Karpathy, *Software Is Changing (Again)*, YC AI Startup School, June 2025 | Partial autonomy, the autonomy slider, keeping AI on a leash, fast generation-verification loops |
| [DORA](https://dora.dev) | The four delivery metrics used in `mukiflow-report` |
| Google Engineering Practices (code review guide) | The reviewer standard: approve changes that improve code health, small CLs |

## Projects that inspired features

No code from these projects is copied into MUKIFLOW. They are credited for ideas, and some can be installed as optional tools (each under its own license).

| Project | Inspiration |
| --- | --- |
| [everything-claude-code](https://github.com/affaan-m/everything-claude-code) | Build-error, refactor and e2e skills; debug-statement hook; verification loop; learning skills from history with confidence; pass@k evals; few MCP servers |
| [i-have-adhd](https://github.com/ayghri/i-have-adhd) | Action-first, short, numbered communication rule |
| [Accord](https://aion0-website.pages.dev/accord) | Contract-first thinking: API contract reviewer and breaking-change check |
| [Ponytail](https://github.com/dietrichgebert/ponytail) | Optional: nudges agents to write less code |
| [Graphify](https://github.com/Graphify-Labs/graphify) | Optional: code knowledge graph for large repos |
| [Orca](https://github.com/stablyai/orca) | Optional: live view of agent worktrees on desktop and phone |

## Tools MUKIFLOW calls (installed separately)

Claude Code, GitHub CLI, jq, git, terraform, tflint, checkov, trivy, conftest, infracost, hadolint, actionlint, kubeconform, helm, gitleaks, oasdiff, Playwright, and the MCP servers listed in [`tools.conf`](tools.conf). Each keeps its own license.

## Trademarks

Claude and Claude Code are trademarks of Anthropic. Linear, Jira/Atlassian, GitHub, Slack, Microsoft, Azure and other names belong to their owners. MUKIFLOW is an independent open-source project and is not affiliated with or endorsed by any of them.
