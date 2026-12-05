#!/usr/bin/env bash
# MUKIFLOW guard (PreToolUse on Read/Edit/Write).
# - blocks secret files for every tool
# - blocks Edit/Write outside the agent's allowed roots (its worktree, .mukiflow, memory, temp)
in="$(cat)"
f="$(printf '%s' "$in" | jq -r '.tool_input.file_path // .tool_input.path // ""')"
tool="$(printf '%s' "$in" | jq -r '.tool_name // ""')"
if printf '%s' "$f" | grep -Eqi '(^|/)\.env($|\.)|(^|/)secrets?(/|$|\.)|\.pem$|\.key$|\.p12$|id_rsa|id_ed25519|(^|/)credentials(\.json)?$|\.tfstate'; then
  echo "MUKIFLOW guardrail blocked access to '$f' (secrets). This needs the human." >&2
  exit 2
fi
if [ "$tool" = Edit ] || [ "$tool" = Write ]; then
  [ -n "${MUKI_ALLOWED_ROOTS:-}" ] || exit 0
  case "$f" in /*) abs="$f" ;; *) abs="$(printf '%s' "$in" | jq -r '.cwd // "."')/$f" ;; esac
  ok=0; IFS=':'
  for r in $MUKI_ALLOWED_ROOTS; do
    [ -n "$r" ] || continue
    case "$abs" in "$r"|"$r"/*) ok=1 ;; esac
    rr="$(cd "$r" 2>/dev/null && pwd -P)"; [ -n "$rr" ] && case "$abs" in "$rr"/*) ok=1 ;; esac
  done
  if [ "$ok" = 0 ]; then
    echo "MUKIFLOW guardrail blocked editing '$f': outside this agent's worktree." >&2
    exit 2
  fi
fi
exit 0
