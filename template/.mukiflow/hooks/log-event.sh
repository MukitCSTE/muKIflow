#!/usr/bin/env bash
# MUKIFLOW event log (PostToolUse). Live view: mukiflow-status --live  or  tail -f .mukiflow/runs/events.jsonl
RUNS="$(cd "$(dirname "$0")/.." && pwd)/runs"
jq -c --arg role "${MUKI_ROLE:-interactive}" '{t:(now|todate), role:$role, session:.session_id, event:.hook_event_name, tool:.tool_name, cwd:.cwd}' \
  >> "$RUNS/events.jsonl" 2>/dev/null || true
[ -n "${MUKI_AGENT_TAG:-}" ] && touch "$RUNS/.alive-$MUKI_AGENT_TAG"
exit 0
