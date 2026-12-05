#!/usr/bin/env bash
# MUKIFLOW Stop hook: a builder cannot finish until the repo's verify command passes.
# Command: .mukiflow/verify.sh (written at onboarding from AGENTS.md; edit it anytime).
in="$(cat)"
case "${MUKI_ROLE:-}" in builder*|tester*) ;; *) exit 0 ;; esac
[ "$(printf '%s' "$in" | jq -r '.stop_hook_active // false')" = true ] && exit 0
v="$(cd "$(dirname "$0")/.." && pwd)/verify.sh"
[ -x "$v" ] || exit 0
if ! out="$("$v" 2>&1)"; then
  printf 'MUKIFLOW: verify failed - fix this before finishing:\n%s\n' "$(printf '%s' "$out" | tail -n 40)" >&2
  exit 2
fi
exit 0
