#!/usr/bin/env bash
# MUKIFLOW post-edit (PostToolUse on Edit/Write): deterministic formatting and fast checks, zero tokens.
# Problems are reported back to the agent (exit 2 shows stderr to it) but never undo the edit.
f="$(jq -r '.tool_input.file_path // ""')"
# leftover debug statements (warn the agent; it decides)
if [ -f "$f" ]; then
  dbg=""
  case "$f" in
    *.js|*.jsx|*.ts|*.tsx|*.vue|*.svelte) dbg="$(grep -nE '^[^/]*(console\.log\(|debugger;)' "$f" | head -n 5)" ;;
    *.py) dbg="$(grep -nE '^[[:space:]]*(breakpoint\(\)|import pdb|pdb\.set_trace)' "$f" | head -n 5)" ;;
    *.go) dbg="$(grep -nE 'fmt\.Println\("DEBUG' "$f" | head -n 5)" ;;
  esac
  if [ -n "$dbg" ]; then printf 'MUKIFLOW: debug statements in %s - remove them unless the repo really logs this way:\n%s\n' "$f" "$dbg" >&2; exit 2; fi
fi
case "$f" in
  *.tf|*.tfvars)
    command -v terraform >/dev/null 2>&1 || exit 0
    terraform fmt "$f" >/dev/null 2>&1
    d="$(dirname "$f")"; msg=""
    if [ -d "$d/.terraform" ]; then out="$(terraform -chdir="$d" validate -no-color 2>&1)" || msg="$msg$out"$'\n'; fi
    if command -v tflint >/dev/null 2>&1; then out="$(tflint --chdir "$d" 2>&1)" || msg="$msg$out"; fi
    if [ -n "$msg" ]; then printf 'MUKIFLOW post-edit checks for %s:\n%s\n' "$f" "$msg" | tail -n 30 >&2; exit 2; fi ;;
esac
exit 0
