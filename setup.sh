#!/usr/bin/env bash
# MUKIFLOW setup for macOS. Runs on your Claude subscription login: no API key, no extra bill. Safe to re-run.
#
# Usage: ./setup.sh [--with=GROUP,...] [--lsp=LANG,...] [--all]
#   (no options)        core: Linear + Playwright MCP, official plugins, Ponytail, Graphify, roles, skills, hooks
#   --with=orca         Orca desktop app (pair the phone app from inside Orca)
#   --with=jira         Atlassian plugin (Jira + Confluence)       --with=gitlab   GitLab plugin
#   --with=slack        Slack plugin                               --with=ms365    Teams + Outlook MCP (ask IT first)
#   --with=terraform    Terraform plugin                           --with=sentry   Sentry plugin
#   --with=devops-tools tflint checkov trivy gitleaks hadolint actionlint kubeconform helm conftest infracost
#   --with=review-extra pr-review-toolkit plugin               --with=api-tools oasdiff (breaking API changes)
#   --with=focus        i-have-adhd output style for your own Claude sessions
#   --with=ecc          everything-claude-code plugin (large: many agents/skills - watch your context)
#   --lsp=typescript,pyright   language servers (binary must be installed)
#   --all               every group except ms365
# Groups are defined in tools.conf; add your own lines in tools.local.conf. MUKI_WITH in config.env adds groups
# on every run. Legacy flags --jira --gitlab --slack --sentry --terraform --ms365 still work.
set -uo pipefail

WITH=""; LSP=""
for a in "$@"; do
  case "$a" in
    --with=*) WITH="$WITH,${a#--with=}" ;;
    --lsp=*)  LSP="${a#--lsp=}" ;;
    --all)    WITH="$WITH,jira,gitlab,slack,terraform,sentry,orca,devops-tools,review-extra,api-tools" ;;
    --jira|--gitlab|--slack|--sentry|--terraform|--ms365) WITH="$WITH,${a#--}" ;;
    -h|--help) sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $a (see --help)"; exit 1 ;;
  esac
done

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
MUKI_HOME="${MUKI_HOME:-$HOME/mukiflow}"
MEMORY_HOME="${MUKI_MEMORY:-$HOME/mukiflow-memory}"

ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
fail() { printf '  \033[31m✗\033[0m %s\n' "$*"; exit 1; }
step() { printf '\n\033[1m%s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# ---------------------------------------------------------------- 1
step "1/7 Safety: Claude subscription only, no API key"
[ -z "${ANTHROPIC_API_KEY:-}" ] || fail "ANTHROPIC_API_KEY is set. Remove it (also from ~/.zshrc), open a new terminal, re-run. Otherwise usage is billed pay-as-you-go."
grep -qs 'ANTHROPIC_API_KEY' "$HOME/.zshrc" "$HOME/.zprofile" "$HOME/.bash_profile" && warn "A shell profile mentions ANTHROPIC_API_KEY. Delete that line."
ok "No API key in this shell"

# ---------------------------------------------------------------- 2
step "2/7 Command-line tools"
have brew || fail "Homebrew is missing. Install it from https://brew.sh and re-run."
for p in git gh jq uv node; do
  if have "$p"; then ok "$p"; else brew install "$p" >/dev/null 2>&1 && ok "$p installed" || warn "$p install failed"; fi
done
if ! have claude; then
  warn "Claude Code is not installed."
  a=n; [ -t 0 ] && { printf '  Install it now with the official installer (curl -fsSL https://claude.ai/install.sh | bash)? [Y/n] '; read -r a; a="${a:-y}"; }
  if [ "$a" = y ] || [ "$a" = Y ]; then
    curl -fsSL https://claude.ai/install.sh | bash && export PATH="$HOME/.local/bin:$PATH"
  fi
  have claude || fail "Claude Code is missing. Install: curl -fsSL https://claude.ai/install.sh | bash   (or: brew install --cask claude-code), then re-run."
fi
ok "claude $(claude --version 2>/dev/null | head -1)"

# ---------------------------------------------------------------- 3
step "3/7 Kit -> $MUKI_HOME (your config.env, tools.local.conf, local/ and state/ are kept)"
mkdir -p "$MUKI_HOME"
if [ "$KIT_DIR" != "$MUKI_HOME" ]; then
  ( cd "$KIT_DIR" && tar --exclude .git --exclude ./config.env --exclude ./tools.local.conf --exclude ./local --exclude ./state -cf - . ) \
    | ( cd "$MUKI_HOME" && tar -xf - ) || fail "Could not copy the kit to $MUKI_HOME"
fi
chmod +x "$MUKI_HOME"/bin/* "$MUKI_HOME"/template/.mukiflow/hooks/*.sh "$MUKI_HOME"/template/.mukiflow/verify.sh "$MUKI_HOME"/setup.sh 2>/dev/null || true
[ -f "$MUKI_HOME/bin/mukiflow-run" ] || fail "Kit files missing in $MUKI_HOME"
mkdir -p "$MUKI_HOME/state" "$MUKI_HOME/local/roles/specialists" "$MUKI_HOME/local/roles/reviewers" \
         "$MUKI_HOME/local/skills" "$MUKI_HOME/local/checks.d" "$MUKI_HOME/local/notify.d" "$MUKI_HOME/local/rules" "$MUKI_HOME/local/drafts"
[ -f "$MUKI_HOME/config.env" ] || { cp "$MUKI_HOME/config.env.example" "$MUKI_HOME/config.env"; chmod 600 "$MUKI_HOME/config.env"; ok "config.env created (edit it for auto-pickup and notifications)"; }
[ -f "$MUKI_HOME/tools.local.conf" ] || printf '# Your own tools, same format as tools.conf. Example:\n# core  plugin  my-plugin@my-marketplace\n' > "$MUKI_HOME/tools.local.conf"
# shellcheck source=/dev/null
. "$MUKI_HOME/config.env"
WITH="$WITH,${MUKI_WITH:-}"
ok "Kit installed"
if [ ! -d "$MEMORY_HOME/.git" ]; then mkdir -p "$MEMORY_HOME/repos"; git -C "$MEMORY_HOME" init -q && ok "Memory repo created: $MEMORY_HOME (push it to a PRIVATE remote for backup)"
else ok "Memory repo exists"; fi

ZRC="$HOME/.zshrc"
if ! grep -qs '>>> mukiflow >>>' "$ZRC"; then
  printf '\n# >>> mukiflow >>>\nexport PATH="%s/bin:$PATH"\nexport PONYTAIL_DEFAULT_MODE=full\n# <<< mukiflow <<<\n' "$MUKI_HOME" >> "$ZRC"
  ok "PATH added to ~/.zshrc (run: source ~/.zshrc)"
else ok "~/.zshrc already set"; fi

# ---------------------------------------------------------------- 4
step "4/7 Claude settings, agents and skills (core + local/)"
mkdir -p "$HOME/.claude/agents" "$HOME/.claude/skills"
S="$HOME/.claude/settings.json"; [ -f "$S" ] || echo '{}' > "$S"; cp "$S" "$S.bak.mukiflow"
tmp="$(mktemp)"
if jq '.env = ((.env // {}) + {"CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS":"1"})' "$S" > "$tmp"; then mv "$tmp" "$S" && ok "Agent teams flag on (backup: settings.json.bak.mukiflow)"
else rm -f "$tmp"; warn "Could not edit $S (is it valid JSON?)"; fi

make_agent() {  # make_agent NAME ROLE_FILE MODEL TOOLS DESCRIPTION
  { printf -- '---\nname: mukiflow-%s\ndescription: %s\ntools: %s\nmodel: %s\n---\n\n' "$1" "$5" "$4" "$3"; sed '/^applies-/d;/^model:/d' "$2"; } \
    > "$HOME/.claude/agents/mukiflow-$1.md"
}
make_agent triage      "$MUKI_HOME/roles/triage.md"      haiku  "Read, Glob, Grep, Write"             "MUKIFLOW triage: one-page brief for a ticket."
make_agent planner     "$MUKI_HOME/roles/planner.md"     opus   "Read, Glob, Grep, Write"             "MUKIFLOW planner: playbook with roles, skills, risk and single/parallel mode."
make_agent plan-review "$MUKI_HOME/roles/plan-review.md" opus   "Read, Glob, Grep, Edit"              "MUKIFLOW plan reviewer: attacks and fixes a playbook before the human sees it."
make_agent tester      "$MUKI_HOME/roles/tester.md"      sonnet "Read, Edit, Write, Glob, Grep, Bash" "MUKIFLOW test agent: failing tests first."
make_agent builder     "$MUKI_HOME/roles/builder.md"     sonnet "Read, Edit, Write, Glob, Grep, Bash" "MUKIFLOW builder: implements a playbook in its worktree."
make_agent reviewer    "$MUKI_HOME/roles/reviewer.md"    opus   "Read, Glob, Grep, Bash, Write"       "MUKIFLOW reviewer: independent PASS/FAIL review."
n=0
for d in "$MUKI_HOME/roles/specialists" "$MUKI_HOME/local/roles/specialists"; do
  for f in "$d"/*.md; do [ -f "$f" ] || continue; r="$(basename "$f" .md)"
    { printf -- '---\nname: mukiflow-%s\ndescription: MUKIFLOW specialist %s. Use for steps tagged role: %s.\ntools: Read, Edit, Write, Glob, Grep, Bash\nmodel: sonnet\n---\n\n' "$r" "$r" "$r"
      cat "$MUKI_HOME/roles/builder.md"; echo; cat "$f"; } > "$HOME/.claude/agents/mukiflow-$r.md"; n=$((n+1)); done
done
for d in "$MUKI_HOME/roles/reviewers" "$MUKI_HOME/local/roles/reviewers"; do
  for f in "$d"/*.md; do [ -f "$f" ] || continue; r="$(basename "$f" .md)"
    make_agent "review-$r" "$f" sonnet "Read, Glob, Grep, Bash, Write" "MUKIFLOW $r reviewer."; n=$((n+1)); done
done
ok "$((n + 6)) agents in ~/.claude/agents (mukiflow-*)"
n=0
for d in "$MUKI_HOME"/skills/*/ "$MUKI_HOME"/local/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue; s="$(basename "$d")"
  mkdir -p "$HOME/.claude/skills/mukiflow-$s"; cp "$d/SKILL.md" "$HOME/.claude/skills/mukiflow-$s/SKILL.md" && n=$((n+1))
done
ok "$n skills in ~/.claude/skills (mukiflow-*)"

# ---------------------------------------------------------------- 5
step "5/7 Tools (tools.conf + tools.local.conf), groups: core${WITH//,/ }"
want() { [ "$1" = core ] && return 0; case ",$WITH," in *",$1,"*) return 0 ;; esac; return 1; }
install_line() {  # group type id args...
  local group="$1" type="$2" id="$3"; shift 3
  case "$type" in
    marketplace) claude plugin marketplace add "$id" >/dev/null 2>&1; ok "marketplace $id" ;;
    plugin) if claude plugin install "$id" --scope user >/dev/null 2>&1; then ok "plugin $id"
            else warn "plugin $id: inside claude run  /plugin install $id  (or search it in /plugin -> Discover)"; fi ;;
    mcp) if claude mcp get "$id" >/dev/null 2>&1; then ok "mcp $id (already)"
         elif claude mcp add --scope user "$@" >/dev/null 2>&1; then ok "mcp $id"
         else warn "mcp $id: run manually: claude mcp add --scope user $*"; fi ;;
    brew) if have "$id" || brew list "$id" >/dev/null 2>&1; then ok "$id"; else brew install "$id" >/dev/null 2>&1 && ok "$id installed" || warn "$id install failed"; fi ;;
    cask) if brew list --cask "${id##*/}" >/dev/null 2>&1; then ok "${id##*/} (already)"; else brew install --cask "$id" >/dev/null 2>&1 && ok "${id##*/} installed" || warn "${id##*/}: brew install --cask $id"; fi ;;
    uvtool) if have "${1:-$id}"; then ok "${1:-$id} (already)"; else uv tool install "$id" >/dev/null 2>&1 && uv tool update-shell >/dev/null 2>&1 && ok "$id installed" || warn "$id: uv tool install $id"; fi ;;
    cmd) if ( PATH="$HOME/.local/bin:$PATH" bash -c "$*" ) >/dev/null 2>&1; then ok "$id"; else warn "$id: run manually: $*"; fi ;;
    *) warn "unknown type '$type' in line: $group $type $id" ;;
  esac
}
for conf in "$MUKI_HOME/tools.conf" "$MUKI_HOME/tools.local.conf"; do
  [ -f "$conf" ] || continue
  while read -r group type id rest; do
    case "$group" in ''|'#'*) continue ;; esac
    want "$group" || continue
    # shellcheck disable=SC2086
    install_line "$group" "$type" "$id" $rest
  done < "$conf"
done
if [ -n "$LSP" ]; then
  IFS=',' read -r -a langs <<< "$LSP"
  for l in "${langs[@]}"; do install_line lsp plugin "${l}-lsp@claude-plugins-official"; done
fi

# ---------------------------------------------------------------- 6
step "6/7 Orca live view"
if [ -d "/Applications/Orca.app" ] || brew list --cask orca >/dev/null 2>&1; then
  ok "Orca installed. Open your repo in Orca; MUKIFLOW worktrees live in ~/mukiflow-worktrees - in Orca use 'Non-Orca worktrees' -> Show."
  ok "Phone: install Orca on iOS/Android and pair it from the desktop app. Run 'mukiflow-watch' or 'mukiflow-status --live' in an Orca terminal to follow it from your phone."
else
  warn "Orca not installed. Add it with: ./setup.sh --with=orca"
fi

# ---------------------------------------------------------------- 7
if [ -t 0 ] && [ "${MUKI_NO_CONNECT:-0}" != 1 ]; then
  step "Connect your accounts (Claude, GitHub, Linear or Jira) - checked live"
  "$MUKI_HOME/bin/mukiflow-connect" || warn "Connect later with: mukiflow-connect"
fi
step "7/7 Done"
cat <<'EOF'
Next:
  1. source ~/.zshrc
  2. mukiflow-connect          (if you skipped it: Claude login, GitHub, Linear or Jira key - checked live)
  3. claude -> /mcp            (optional: sign in to the Linear / Atlassian MCP for your own Claude sessions)
  4. cd <repo> && mukiflow-init --key JUN

One ticket by hand:          cd <repo> && mukiflow-run JUN-123
Auto-pickup (24/7):          mukiflow-watch --install
Answer gates:                mukiflow-approve   (or Linear comment "/mukiflow plan y" with MUKI_LINEAR_COMMENTS=1)
See everything:              mukiflow-status [--live]      Report: mukiflow-report --all
Stop everything:             mukiflow-stop                 Update the kit: mukiflow-update
Health check:                mukiflow-doctor               Learn new skills: mukiflow-learn
Extend:                      ~/mukiflow/local/ (roles, reviewers, skills, rules, checks.d, notify.d, guard-deny.txt), tools.local.conf
EOF
