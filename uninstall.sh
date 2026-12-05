#!/usr/bin/env bash
# MUKIFLOW uninstaller. Safe by default: your config and memory are backed up or kept, never silently deleted.
#
#   bash uninstall.sh                    remove the kit from this machine (asks first)
#   bash uninstall.sh --repo PATH        also remove MUKIFLOW from one repo (.mukiflow/, CLAUDE.local.md lines, git excludes)
#   bash uninstall.sh --purge-memory     also delete ~/mukiflow-memory (lessons for all repos) - cannot be undone
#   bash uninstall.sh --yes              do not ask
#
# Plugins and MCP servers installed by setup.sh are NOT removed (you may use them elsewhere); the exact
# remove commands are printed at the end.
set -uo pipefail
MUKI_HOME="${MUKI_HOME:-$HOME/mukiflow}"
MEMORY_HOME="${MUKI_MEMORY:-$HOME/mukiflow-memory}"
WORKTREES="${MUKI_WORKTREES:-$HOME/mukiflow-worktrees}"
YES=0; PURGE=0; REPOS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --yes|-y) YES=1; shift ;;
    --purge-memory) PURGE=1; shift ;;
    --repo) REPOS+=("$2"); shift 2 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done
ok() { printf '  \033[32mok\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!!\033[0m %s\n' "$*"; }

echo "This removes MUKIFLOW from $MUKI_HOME, ~/.claude (mukiflow-* agents and skills), ~/.zshrc and the background watcher."
[ "${#REPOS[@]}" -gt 0 ] && echo "Repos: ${REPOS[*]}"
[ "$PURGE" = 1 ] && echo "ALSO DELETES the memory repo $MEMORY_HOME."
if [ "$YES" != 1 ]; then printf 'Continue? [y/N] '; read -r a; [ "$a" = y ] || { echo "Nothing changed."; exit 0; }; fi

# 1. stop running agents and the watcher
[ -x "$MUKI_HOME/bin/mukiflow-stop" ] && "$MUKI_HOME/bin/mukiflow-stop" >/dev/null 2>&1 && ok "Running agents stopped"
PLIST="$HOME/Library/LaunchAgents/dev.mukiflow.watch.plist"
if [ -f "$PLIST" ]; then launchctl unload "$PLIST" >/dev/null 2>&1; rm -f "$PLIST"; ok "Background watcher removed"; fi

# 2. per-repo cleanup (only what mukiflow-init added)
for r in "${REPOS[@]}"; do
  if ! git -C "$r" rev-parse --git-dir >/dev/null 2>&1; then warn "$r is not a git repo - skipped"; continue; fi
  rm -rf "$r/.mukiflow" "$r/graphify-out"
  if [ -f "$r/CLAUDE.local.md" ]; then
    grep -vxF -e '@.mukiflow/AGENTS.md' -e '@.mukiflow/memory/index.md' "$r/CLAUDE.local.md" > "$r/CLAUDE.local.md.tmp" || true
    if [ -s "$r/CLAUDE.local.md.tmp" ]; then mv "$r/CLAUDE.local.md.tmp" "$r/CLAUDE.local.md"; else rm -f "$r/CLAUDE.local.md" "$r/CLAUDE.local.md.tmp"; fi
  fi
  ex="$(git -C "$r" rev-parse --git-common-dir)/info/exclude"; case "$ex" in /*) ;; *) ex="$r/$ex" ;; esac
  if [ -f "$ex" ]; then grep -vxF -e '.mukiflow/' -e 'CLAUDE.local.md' -e 'graphify-out/' "$ex" > "$ex.tmp"; mv "$ex.tmp" "$ex"; fi
  ok "Removed from repo $r (branches mukiflow/* and open PRs are left as they are)"
done

# 3. Claude agents, skills and the settings flag
rm -rf "$HOME"/.claude/skills/mukiflow-* "$HOME"/.claude/agents/mukiflow-*
ok "mukiflow-* agents and skills removed from ~/.claude"
S="$HOME/.claude/settings.json"
if [ -f "$S" ] && command -v jq >/dev/null; then
  tmp="$(mktemp)"; jq 'if .env then .env |= del(.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS) else . end' "$S" > "$tmp" && mv "$tmp" "$S" && ok "Agent teams flag removed from settings.json"
  rm -f "$S.bak.mukiflow"
fi

# 4. shell profile block
ZRC="$HOME/.zshrc"
if grep -qs '>>> mukiflow >>>' "$ZRC"; then
  sed '/# >>> mukiflow >>>/,/# <<< mukiflow <<</d' "$ZRC" > "$ZRC.tmp" && mv "$ZRC.tmp" "$ZRC" && ok "PATH block removed from ~/.zshrc"
fi

# 5. the kit (config and your own extensions are backed up first)
if [ -d "$MUKI_HOME" ]; then
  B="$HOME/mukiflow-backup-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$B"
  for f in config.env tools.local.conf local; do [ -e "$MUKI_HOME/$f" ] && cp -R "$MUKI_HOME/$f" "$B/"; done
  chmod 700 "$B"; rm -rf "$MUKI_HOME"
  ok "Kit removed; your config.env, tools.local.conf and local/ are in $B (contains secrets: delete when done)"
fi

# 6. worktrees and memory
if [ -d "$WORKTREES" ]; then
  if [ -z "$(ls -A "$WORKTREES" 2>/dev/null)" ]; then rmdir "$WORKTREES"; ok "Empty worktrees folder removed"
  else warn "Kept $WORKTREES (unfinished tickets). Remove each with: git worktree remove <path>"; fi
fi
if [ "$PURGE" = 1 ]; then rm -rf "$MEMORY_HOME"; ok "Memory repo deleted"
elif [ -d "$MEMORY_HOME" ]; then ok "Memory kept at $MEMORY_HOME (delete it yourself, or re-run with --purge-memory)"; fi

cat <<'EOF'

Done. Open a new terminal. Optional, only if you do not use them elsewhere:
  claude plugin uninstall ponytail@ponytail     (and any other plugin from tools.conf you no longer want)
  claude mcp remove linear --scope user         (same for playwright, microsoft-learn, azure, ms365)
  uv tool uninstall graphifyy
  claude setup-token tokens: revoke at claude.ai -> Settings if you created one only for MUKIFLOW
EOF
