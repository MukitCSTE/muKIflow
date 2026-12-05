#!/usr/bin/env bash
# MUKIFLOW guard (PreToolUse on Bash). Deny patterns: core + local + repo guard-deny.txt. Exit 2 = block.
cmd="$(jq -r '.tool_input.command // ""')"
here="$(cd "$(dirname "$0")/.." && pwd)"
for f in "${MUKI_HOME:-$HOME/mukiflow}/guard-deny.txt" "${MUKI_HOME:-$HOME/mukiflow}/local/guard-deny.txt" "$here/extensions/guard-deny.txt"; do
  [ -f "$f" ] || continue
  while IFS= read -r re; do
    case "$re" in ''|'#'*) continue ;; esac
    if printf '%s' "$cmd" | grep -Eqi -- "$re"; then
      echo "MUKIFLOW guardrail blocked: '$cmd' (rule: $re). This needs the human. Note it in your handoff instead." >&2
      exit 2
    fi
  done < "$f"
done
exit 0
