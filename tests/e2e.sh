#!/usr/bin/env bash
# End-to-end tests for MUKIFLOW with stubbed claude, gh, Linear and webhooks. No accounts or network needed.
# Usage: tests/e2e.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
W="$(mktemp -d)"
trap 'mukiflow-stop >/dev/null 2>&1; pkill -f "$W" 2>/dev/null; rm -rf "$W"' EXIT
PASSED=0; FAILED=0
pass() { PASSED=$((PASSED+1)); printf '  \033[32mPASS\033[0m %s\n' "$*"; }
fail() { FAILED=$((FAILED+1)); printf '  \033[31mFAIL\033[0m %s\n' "$*"; }
check() { local n="$1"; shift; if "$@" >/dev/null 2>&1; then pass "$n"; else fail "$n"; fi; }
section() { printf '\n%s\n' "$*"; }
wait_for() {  # wait_for SECONDS CMD...
  local s="$1"; shift; local i=0
  while [ "$i" -lt "$((s * 5))" ]; do "$@" >/dev/null 2>&1 && return 0; sleep 0.2; i=$((i+1)); done; return 1
}

# shellcheck source=stubs.sh
. "$ROOT/tests/stubs.sh"
export HOME="$W/home"; mkdir -p "$HOME/.claude"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
unset ANTHROPIC_API_KEY LINEAR_API_KEY JIRA_BASE_URL JIRA_EMAIL JIRA_API_TOKEN SLACK_WEBHOOK_URL TEAMS_WEBHOOK_URL || true
export STUB_LOG="$W/prompts.log" GH_LOG="$W/gh.log" GH_DIR="$W/gh" CURL_DIR="$W/curl" NOTIFY_LOG="$W/notify.log"
export MUKI_WATCHDOG_POLL=1 MUKI_GATE_POLL=1 MUKI_CI_POLL=1 MUKI_MAC_NOTIFY=0 MUKI_TEST_FIRST=1
mkdir -p "$GH_DIR" "$CURL_DIR"
make_stubs "$W/stub"
export PATH="$W/stub:$HOME/mukiflow/bin:$PATH"
MH="$HOME/mukiflow"

# ------------------------------------------------------------------ setup
section "setup.sh"
echo '{"env":{"KEEP":"1"}}' > "$HOME/.claude/settings.json"
check "refuses API key"              bash -c "! ANTHROPIC_API_KEY=x bash '$ROOT/setup.sh'"
bash "$ROOT/setup.sh" > "$W/setup.log" 2>&1
check "kit installed"                test -x "$MH/bin/mukiflow-watch"
check "config.env created, private"  bash -c "[ \"\$(stat -c %a '$MH/config.env' 2>/dev/null || stat -f %Lp '$MH/config.env')\" = 600 ]"
check "settings merged, keys kept"   jq -e '.env.KEEP=="1" and .env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=="1"' "$HOME/.claude/settings.json"
check "role agents installed"        test -f "$HOME/.claude/agents/mukiflow-plan-review.md"
check "specialist agents installed"  test -f "$HOME/.claude/agents/mukiflow-devops-dev.md"
check "72 skills installed"          test "$(find "$HOME/.claude/skills" -name SKILL.md | wc -l | tr -d ' ')" -ge 72
check "MAF/Langfuse/Terraform-Azure" test -f "$HOME/.claude/skills/mukiflow-microsoft-agent-framework/SKILL.md" -a -f "$HOME/.claude/skills/mukiflow-langfuse-llm-observability/SKILL.md" -a -f "$HOME/.claude/skills/mukiflow-terraform-azure/SKILL.md"
check "Azure/.NET/SRE skills"        test -f "$HOME/.claude/skills/mukiflow-azure-pipelines/SKILL.md" -a -f "$HOME/.claude/skills/mukiflow-dotnet-efcore/SKILL.md" -a -f "$HOME/.claude/skills/mukiflow-sre-slo/SKILL.md"
check "sre + mlops specialists"      test -f "$HOME/.claude/agents/mukiflow-sre.md" -a -f "$HOME/.claude/agents/mukiflow-mlops-engineer.md"
check "core tools from tools.conf"   grep -q "plugin frontend-design" "$W/setup.log"
echo "core cmd mytool touch $W/mytool-installed" >> "$MH/tools.local.conf"
mkdir -p "$MH/local/skills/my-skill"; printf -- '---\nname: mukiflow-my-skill\ndescription: x\n---\nx\n' > "$MH/local/skills/my-skill/SKILL.md"
bash "$ROOT/setup.sh" --with=orca,devops-tools,jira --lsp=typescript > "$W/setup2.log" 2>&1
check "tools.local.conf line ran"    test -f "$W/mytool-installed"
check "local skill installed"        test -f "$HOME/.claude/skills/mukiflow-my-skill/SKILL.md"
check "--with groups installed"      bash -c "grep -q atlassian '$W/setup2.log' && grep -q tflint '$W/setup2.log' && grep -q orca '$W/setup2.log'"
check "--lsp installs server"        grep -q "typescript-lsp" "$W/setup2.log"
check "re-run keeps one PATH block"  test "$(grep -c '>>> mukiflow >>>' "$HOME/.zshrc")" = 1
check "--help works"                 bash "$ROOT/setup.sh" --help
check "unknown option fails"         bash -c "! bash '$ROOT/setup.sh' --nope"

# ------------------------------------------------------------------ repo + init
section "mukiflow-connect"
printf 'linear\nlin_new\n' > "$W/c1"
MUKI_NO_BROWSER=1 MUKI_TTY="$W/c1" mukiflow-connect > "$W/connect1.log" 2>&1
check "Linear key checked live"      grep -q "Linear connected as Test User" "$W/connect1.log"
check "key saved, config private"    bash -c "grep -q '^LINEAR_API_KEY=lin_new' '$MH/config.env' && [ \"\$(stat -c %a '$MH/config.env' 2>/dev/null || stat -f %Lp '$MH/config.env')\" = 600 ]"
printf 'jira\nhttps://acme.atlassian.test\nme@acme.test\njt\n' > "$W/c2"
MUKI_NO_BROWSER=1 MUKI_TTY="$W/c2" mukiflow-connect > "$W/connect2.log" 2>&1
check "Jira checked live"            grep -q "Jira connected as Jira User" "$W/connect2.log"
check "re-run replaces, no dupes"    test "$(grep -c '^MUKI_TICKET_SOURCE=.*# mukiflow-connect' "$MH/config.env")" = 1
sed -i.bak '/# mukiflow-connect$/d' "$MH/config.env" && rm -f "$MH/config.env.bak"

section "mukiflow-init"
git init -q --bare "$W/origin.git"
git clone -q "$W/origin.git" "$W/repo" 2>/dev/null
cd "$W/repo" || exit 1
echo base > README; git add .; git commit -qm init; git push -q origin HEAD:main 2>/dev/null
git remote set-head origin main >/dev/null 2>&1 || true
mukiflow-init --no-graphify > "$W/init.log" 2>&1
check "onboarding wrote AGENTS.md"   grep -q "test.sh" .mukiflow/AGENTS.md
check "verify.sh written"            test -x .mukiflow/verify.sh
check "memory outside repo"          test -L .mukiflow/memory
check "CLAUDE.local.md links rules"  grep -q "@.mukiflow/AGENTS.md" CLAUDE.local.md
check "repo stays clean in git"      test -z "$(git status --porcelain)"
check "repo extension dirs"          test -d .mukiflow/extensions/checks.d
check "init asks for ticket key"     grep -q "mukiflow-init --key" "$W/init.log"
RREPO="$(cd "$W/repo" && pwd -P)"
mukiflow-init --no-graphify --key ENG > "$W/init2.log" 2>&1
check "init --key connects repo"     bash -c "grep -q 'Connected: ENG tickets' '$W/init2.log' && grep -q 'ENG=$RREPO' '$MH/config.env'"
mukiflow-init --no-graphify --key ENG > "$W/init3.log" 2>&1
check "init --key is idempotent"     bash -c "grep -q 'Already connected' '$W/init3.log' && [ \$(grep -c 'ENG=$RREPO' '$MH/config.env') = 1 ]"
check "sandbox on, no escape hatch"  jq -e '.sandbox.enabled and (.sandbox.allowUnsandboxedCommands|not)' .mukiflow/claude-settings.json
check "sandbox allows registries"    jq -e '.sandbox.network.allowedDomains | index("registry.npmjs.org")' .mukiflow/claude-settings.json
check "sandbox can write git data"   jq -e --arg g "$(cd "$W/repo/.git" && pwd -P)" '.sandbox.filesystem.allowWrite | index($g)' .mukiflow/claude-settings.json
check "hooks kept with sandbox"      jq -e '.hooks.PreToolUse and .hooks.Stop' .mukiflow/claude-settings.json

# ------------------------------------------------------------------ hooks
section "hooks"
H=.mukiflow/hooks
g() { printf '{"tool_input":{"command":%s}}' "$(jq -Rn --arg c "$1" '$c')" | MUKI_HOME="$MH" "$H/guard.sh" 2>/dev/null; }
for c in "terraform apply" "git push origin main" "kubectl --context=aks-prod delete pod x" "helm upgrade a ." \
         "cat .env" "gh pr merge 1" "rm -rf ~/" "printenv" "aws ec2 terminate-instances --instance-ids i-1" \
         "sqlmap -u http://x" "nmap -sS 10.0.0.1" "hydra -l admin x"; do
  if g "$c"; then fail "blocks: $c"; else pass "blocks: $c"; fi
done
for c in "terraform plan" "npm test" "git commit -m x" "kubectl get pods" "docker compose --env-file a up"; do
  if g "$c"; then pass "allows: $c"; else fail "allows: $c"; fi
done
echo 'make +deploy' > "$MH/local/guard-deny.txt"
echo 'psql .*drop' > .mukiflow/extensions/guard-deny.txt
if g "make deploy"; then fail "local guard rule"; else pass "local guard rule"; fi
if g "psql -c 'drop table x'"; then fail "repo guard rule"; else pass "repo guard rule"; fi
gf() { printf '{"tool_name":"%s","cwd":"%s","tool_input":{"file_path":"%s"}}' "$1" "$W/wt" "$2" | MUKI_ALLOWED_ROOTS="$W/wt" "$H/guard-files.sh" 2>/dev/null; }
mkdir -p "$W/wt"
if gf Read /r/.env; then fail "blocks reading .env"; else pass "blocks reading .env"; fi
if gf Edit "$W/repo/src/a.ts"; then fail "blocks edit outside worktree"; else pass "blocks edit outside worktree"; fi
if gf Edit "$W/wt/src/a.ts"; then pass "allows edit inside worktree"; else fail "allows edit inside worktree"; fi
if gf Edit "src/a.ts"; then pass "allows relative edit inside worktree"; else fail "allows relative edit inside worktree"; fi
printf '#!/usr/bin/env bash\necho tests failed; exit 1\n' > .mukiflow/verify.sh
if echo '{}' | MUKI_ROLE=builder "$H/stop-verify.sh" 2>/dev/null; then fail "stop hook blocks failing verify"; else pass "stop hook blocks failing verify"; fi
check "stop hook ignores reviewer"   bash -c "echo '{}' | MUKI_ROLE=reviewer '$H/stop-verify.sh'"
check "stop hook avoids loop"        bash -c "echo '{\"stop_hook_active\":true}' | MUKI_ROLE=builder '$H/stop-verify.sh'"
printf '#!/usr/bin/env bash\nexit 0\n' > .mukiflow/verify.sh
echo '{"session_id":"s","hook_event_name":"PostToolUse","tool_name":"Bash"}' | MUKI_AGENT_TAG=x "$H/log-event.sh"
printf 'x = 1\n  console.log(x)\n' > "$W/dbg.ts"
if echo "{\"tool_input\":{\"file_path\":\"$W/dbg.ts\"}}" | "$H/post-edit.sh" 2>/dev/null; then fail "flags leftover console.log"; else pass "flags leftover console.log"; fi
check "event log + liveness"         bash -c "test -f .mukiflow/runs/.alive-x && tail -1 .mukiflow/runs/events.jsonl | grep -q Bash"

# ------------------------------------------------------------------ extensions
mkdir -p "$MH/local/roles/specialists" "$MH/local/roles/reviewers" "$MH/local/checks.d" "$MH/local/notify.d"
echo "Specialist focus: data pipelines." > "$MH/local/roles/specialists/data-dev.md"
printf 'applies-files: hello\\.txt\napplies-risk:\nmodel: haiku\n\nYou are a perf reviewer.\n' > "$MH/local/roles/reviewers/perf.md"
printf '#!/usr/bin/env bash\necho custom check ran\n' > "$MH/local/checks.d/custom.sh"
printf '#!/usr/bin/env bash\necho "$1" >> %s/notify-d.log\n' "$W" > "$MH/local/notify.d/test.sh"
chmod +x "$MH/local/checks.d/custom.sh" "$MH/local/notify.d/test.sh"

# ------------------------------------------------------------------ single path
section "mukiflow-run: single path, interactive gates"
printf 'c\nmake it smaller\ny\ny\n' > "$W/a1"
MUKI_TTY="$W/a1" mukiflow-run ENG-1 > "$W/run1.log" 2>&1; rc=$?
check "exits 0"                      test "$rc" = 0
check "triage brief"                 test -s .mukiflow/runs/ENG-1-brief.md
check "plan review ran"              grep -q "## Plan review" .mukiflow/playbooks/ENG-1.md
check "change request reached planner" grep -q "make it smaller" "$STUB_LOG"
check "planner sees local role"      grep -q "data-dev" "$STUB_LOG"
check "planner sees AI/data roles"   bash -c "grep -q 'ai-engineer' '$STUB_LOG' && grep -q 'data-engineer' '$STUB_LOG'"
check "reviewer uses senior standard" grep -q "over-engineering" "$STUB_LOG.sys"
check "planner gets skill catalog"   grep -q "skills-catalog.md" "$STUB_LOG"
check "catalog has local skill"      grep -q "^- my-skill:" .mukiflow/runs/skills-catalog.md
check "catalog has descriptions"     grep -q "^- dotnet: .NET" .mukiflow/runs/skills-catalog.md
check "tests written first"          bash -c "git -C '$HOME/mukiflow-worktrees/repo/ENG-1' log --format=%s | tail -n 2 | head -n 1 | grep -q 'tests first'"
check "custom check ran"             grep -q "custom.sh: PASS" .mukiflow/runs/ENG-1-checks.md
check "local reviewer applied"       test -f .mukiflow/runs/ENG-1-review-perf.md
check "security skipped (low risk)"  test ! -f .mukiflow/runs/ENG-1-review-security.md
check "branch pushed"                git ls-remote --exit-code --heads "$W/origin.git" mukiflow/ENG-1
check "PR opened"                    grep -q "pr create" "$GH_LOG"
check "PR title has ticket key"      grep -q -- "--title ENG-1 Add hello " "$GH_LOG"
check "Gate 1 shows execution path"  grep -q "Execution path: single playbook: 1 builder" "$W/run1.log"
check "follow-up draft queued"       jq -e '.source == "ENG-1" and .project == "ENG"' "$MH/state/ticket-drafts/draft-ENG-1-1.meta"
check "PR body has reviews + checks" bash -c "grep -q 'review-perf' .mukiflow/runs/ENG-1-pr.md && grep -q 'Automated checks' .mukiflow/runs/ENG-1-pr.md"
check "status pr-open"               test "$(cat "$MH/state/ENG-1.status")" = pr-open
check "memory lesson saved"          grep -q "stub lesson" "$HOME/mukiflow-memory/repos/repo/index.md"
check "memory committed"             git -C "$HOME/mukiflow-memory" log --oneline -1
check "notify.d channel got message" grep -q "ENG-1 PR opened" "$W/notify-d.log"
check "user repo untouched"          test ! -f hello.txt
check "rules reach every agent"      grep -q "Rule: how you write for the human" "$STUB_LOG.sys"
check "senior-engineer rule reaches agents" grep -q "Rule: work like a senior software" "$STUB_LOG.sys"
check "memory agent loads no MCP tools" grep -q "^memory --disallowedTools mcp__\*" "$STUB_LOG.flags"
check "planner keeps ticket MCP"     bash -c "! grep -q '^planner --disallowedTools mcp__\*' '$STUB_LOG.flags'"
check "opus roles get a fallback"    grep -q "^planner --fallback-model sonnet" "$STUB_LOG.flags"

# ------------------------------------------------------------------ parallel path
section "mukiflow-run: parallel groups, security reviewer"
printf 'y\ny\n' > "$W/a2"
STUB_MODE=parallel MUKI_TTY="$W/a2" mukiflow-run ENG-2 > "$W/run2.log" 2>&1; rc=$?
WT2="$HOME/mukiflow-worktrees/repo/ENG-2"
check "exits 0"                      test "$rc" = 0
check "group A built"                test -f "$WT2/group-A.txt"
check "group B built"                test -f "$WT2/group-B.txt"
check "group worktrees cleaned"      test ! -d "$WT2-A"
check "Gate 1 shows parallel path"   grep -q "Execution path: parallel: 2 agents in separate worktrees (groups A B), roles: devops-dev ui-dev - infra and UI are independent" "$W/run2.log"
check "devops + ui specialists used" bash -c "grep -q 'group A -> devops-dev' '$W/run2.log' && grep -q 'group B -> ui-dev' '$W/run2.log'"
check "security reviewer ran (medium risk)" test -f .mukiflow/runs/ENG-2-review-security.md
check "builder denied cloud MCPs"   grep -q "^builder.* --disallowedTools mcp__azure," "$STUB_LOG.flags"
check "reliability reviewer ran"   test -f .mukiflow/runs/ENG-2-review-reliability.md

# ------------------------------------------------------------------ escalation
section "mukiflow-run: escalation after failed reviews"
printf 'y\n' > "$W/a3"
STUB_SEC_VERDICT=FAIL STUB_MODE=parallel MUKI_MAX_FIX=2 MUKI_TTY="$W/a3" mukiflow-run ENG-3 > "$W/run3.log" 2>&1; rc=$?
check "exit 2"                       test "$rc" = 2
check "fix round read reviews"       grep -q "Fix every blocker" "$STUB_LOG"
check "nothing pushed"               bash -c "! git ls-remote --exit-code --heads '$W/origin.git' mukiflow/ENG-3"
check "status escalated"             test "$(cat "$MH/state/ENG-3.status")" = escalated

section "definition of done: replan stop and unverified checks"
printf 'y\n' > "$W/a12"
STUB_DOD=fail3 MUKI_TTY="$W/a12" mukiflow-run ENG-12 > "$W/run12.log" 2>&1; rc=$?
check "many DoD fails -> ask human"  bash -c "[ '$rc' = 2 ] && grep -q 'definition-of-done checks failed' '$W/run12.log' && grep -q 'ROOT CAUSE: plan misses' '$W/run12.log'"
check "no fix loop after replan stop" test ! -e .mukiflow/runs/ENG-12-fix-2.json
printf 'y\ny\n' > "$W/a13"
STUB_DOD=unverified MUKI_TTY="$W/a13" mukiflow-run ENG-13 > "$W/run13.log" 2>&1
check "unverified shown at Gate 2"   grep -q "1 DoD check(s) unverified" "$W/run13.log"

# ------------------------------------------------------------------ unattended gates
section "unattended: gates via mukiflow-approve and Linear comment"
MUKI_PR_TITLE="[{ticket}] {title}" LINEAR_API_KEY=lin_test MUKI_LINEAR_COMMENTS=1 MUKI_NONINTERACTIVE=1 mukiflow-run ENG-4 > "$W/run4.log" 2>&1 &
p4=$!
check "waits at plan gate"           wait_for 30 grep -qx waiting-plan "$MH/state/ENG-4.status"
check "approve lists ticket"         bash -c "mukiflow-approve | grep -q 'ENG-4  waiting at gate .plan.'"
mukiflow-approve ENG-4 plan y >/dev/null
check "waits at PR gate"             wait_for 30 grep -qx waiting-pr "$MH/state/ENG-4.status"
echo '{"data":{"issue":{"comments":{"nodes":[{"body":"/mukiflow pr y","createdAt":"2999-01-01T00:00:00Z","user":{"isMe":true}}]}}}}' > "$CURL_DIR/comments.json"
wait "$p4"; rc=$?
rm -f "$CURL_DIR/comments.json"
check "Linear comment approved PR"   test "$rc" = 0
check "status pr-open"               test "$(cat "$MH/state/ENG-4.status")" = pr-open
check "plan posted to Linear"        grep -q "linear-comment" "$NOTIFY_LOG"
check "Linear snapshot for agents"   grep -q "Linear desc" .mukiflow/runs/ENG-4-ticket.md
check "snapshot replaces ticket MCP" grep -q "Ticket text (snapshot from Linear)" "$STUB_LOG"
check "agents never get credentials" test ! -f "$STUB_LOG.leak"
check "Linear: In Progress then In Review" bash -c "grep -n 'linear-state s1' '$NOTIFY_LOG' | head -n1 | cut -d: -f1 > '$W/l1'; grep -n 'linear-state s2' '$NOTIFY_LOG' | head -n1 | cut -d: -f1 > '$W/l2'; [ -s '$W/l1' ] && [ \$(cat '$W/l1') -lt \$(cat '$W/l2') ]"
check "custom PR title format"       grep -q -- "--title \[ENG-4\] Add hello " "$GH_LOG"

# ------------------------------------------------------------------ ticket drafts: the human decides before anything is created
section "mukiflow-ticket"
export LINEAR_API_KEY=lin_test MUKI_REPOS="ENG=$W/repo"
printf 'c\n' > "$W/t1"
MUKI_TTY="$W/t1" mukiflow-ticket "Login button does nothing on Safari" > "$W/ticket1.log" 2>&1
check "draft shown before creating"  grep -q "Suggestion: new" "$W/ticket1.log"
check "related ticket found"         grep -q "ENG-7 Login broken" "$W/ticket1.log"
check "created after human said c"   grep -q "linear-create Login button does nothing on Safari labels=\[\"label-bug\"\]" "$NOTIFY_LOG"
check "project from repo mapping"    grep -q "Created ENG-500" "$W/ticket1.log"
check "ticket writer has no MCP"     grep -q "^ticket-writer --disallowedTools mcp__\*" "$STUB_LOG.flags"
n0="$(grep -c linear-create "$NOTIFY_LOG")"
STUB_TICKET_REC="update ENG-7" MUKI_NONINTERACTIVE=1 mukiflow-ticket "Login is broken again" > "$W/ticket2.log" 2>&1
D2="$(sed -n 's/^Draft \(draft-[^ ]*\) waits.*/\1/p' "$W/ticket2.log")"
check "unattended: only a draft"     test "$(grep -c linear-create "$NOTIFY_LOG")" = "$n0"
check "draft listed"                 bash -c "mukiflow-ticket --list | grep -q '$D2'"
check "approve shows drafts"         bash -c "mukiflow-approve | grep -q 'ticket draft(s) waiting'"
mukiflow-ticket --decide "$D2" u ENG-7 > "$W/ticket3.log" 2>&1
check "added to existing ticket"     grep -q "Added to ENG-7" "$W/ticket3.log"
check "comment posted, no new ticket" bash -c "test \"\$(grep -c linear-create '$NOTIFY_LOG')\" = '$n0' && grep -q linear-comment '$NOTIFY_LOG'"
mukiflow-ticket --decide draft-ENG-1-1 n > "$W/ticket4.log" 2>&1
check "discarded, nothing sent"      bash -c "grep -q Discarded '$W/ticket4.log' && test \"\$(grep -c linear-create '$NOTIFY_LOG')\" = '$n0'"
check "decisions archived"           test -f "$MH/state/ticket-drafts/done/$D2.done"
printf 'c\n' > "$W/t5"
STUB_TICKET_TYPE=feature MUKI_TICKET_SOURCE=jira JIRA_BASE_URL=https://acme.atlassian.test JIRA_EMAIL=me@acme.test JIRA_API_TOKEN=jt \
  MUKI_TTY="$W/t5" mukiflow-ticket --project PAY "Export orders as CSV" > "$W/ticket5.log" 2>&1
check "Jira: feature -> Story"       grep -q "jira-create Login button does nothing on Safari type=Story" "$NOTIFY_LOG"
check "Jira: new key shown"          grep -q "Created PAY-77" "$W/ticket5.log"
unset LINEAR_API_KEY MUKI_REPOS

# ------------------------------------------------------------------ Jira as ticket source
section "Jira: snapshot, comments, gate reply by Jira comment, JQL pickup"
export MUKI_TICKET_SOURCE=jira JIRA_BASE_URL=https://acme.atlassian.test JIRA_EMAIL=me@acme.test JIRA_API_TOKEN=jt MUKI_TICKET_COMMENTS=1
echo '{"comments":[{"author":{"accountId":"someone-else"},"body":"/mukiflow plan y"}]}' > "$CURL_DIR/jira-comments.json"
MUKI_NONINTERACTIVE=1 mukiflow-run PAY-7 > "$W/runj.log" 2>&1 &
pj=$!
check "Jira snapshot for agents"     wait_for 30 grep -q "acceptance: works" .mukiflow/runs/PAY-7-ticket.md
check "waits at plan gate (Jira)"    wait_for 30 grep -qx waiting-plan "$MH/state/PAY-7.status"
sleep 2
check "ignores other people's reply" grep -qx waiting-plan "$MH/state/PAY-7.status"
echo '{"comments":[{"author":{"accountId":"me-1"},"body":"/mukiflow plan y"},{"author":{"accountId":"me-1"},"body":"/mukiflow pr y"}]}' > "$CURL_DIR/jira-comments.json"
wait "$pj"; rc=$?
rm -f "$CURL_DIR/jira-comments.json"
check "Jira comments approved gates" test "$rc" = 0
check "plan posted to Jira"          grep -q "jira-comment \*\*MUKIFLOW plan" "$NOTIFY_LOG"
check "Jira: transitions to In Progress + In Review" bash -c "grep -q 'jira-transition 21' '$NOTIFY_LOG' && grep -q 'jira-transition 31' '$NOTIFY_LOG'"
check "PR link posted to Jira"       grep -q "jira-comment MUKIFLOW opened a PR" "$NOTIFY_LOG"
check "agents never get Jira token"  test ! -f "$STUB_LOG.leak"
echo '{"issues":[{"key":"PAY-8","fields":{"summary":"Low one","priority":{"name":"Low"},"project":{"key":"PAY"},"labels":["mukiflow"]}},{"key":"PAY-9","fields":{"summary":"Urgent","priority":{"name":"Highest"},"project":{"key":"PAY"},"labels":["mukiflow"]}}]}' > "$CURL_DIR/jira-search.json"
( . "$MH/lib/common.sh"; ticket_assigned ) > "$W/jira-queue.jsonl" 2>/dev/null
check "JQL search endpoint"          grep -q '/rest/api/3/search/jql?jql=assignee' "$NOTIFY_LOG"
check "sorted by Jira priority"      test "$(head -n 1 "$W/jira-queue.jsonl" | jq -r .identifier)" = PAY-9
check "project key as team"          test "$(head -n 1 "$W/jira-queue.jsonl" | jq -r .team.key)" = PAY
rm -f "$CURL_DIR/jira-search.json"
unset MUKI_TICKET_SOURCE JIRA_BASE_URL JIRA_EMAIL JIRA_API_TOKEN MUKI_TICKET_COMMENTS

# ------------------------------------------------------------------ budget gate
section "budget gate"
printf 'n\n' > "$W/a5"
MUKI_TICKET_BUDGET=0.25 MUKI_TTY="$W/a5" mukiflow-run ENG-5 > "$W/run5.log" 2>&1
check "stops at 80% budget"          test "$(cat "$MH/state/ENG-5.status")" = stopped
check "budget gate logged"           grep -q '"step":"budget"' .mukiflow/runs/runs.jsonl

# ------------------------------------------------------------------ ship: PR watcher, Gate 3, merge, pipeline, health
section "mukiflow-ship"
WT1="$HOME/mukiflow-worktrees/repo/ENG-1"
git -C "$WT1" push -q origin HEAD:main 2>/dev/null
SHA="$(git -C "$WT1" rev-parse HEAD)"
jq -n --arg s "$SHA" '{number:1,url:"https://github.com/x/y/pull/1",state:"OPEN",reviewDecision:"REVIEW_REQUIRED",mergeCommit:{oid:$s},baseRefName:"main"}' > "$GH_DIR/pr.json"
echo '[{"user":{"login":"reviewer1"},"path":"hello.txt","line":1,"body":"rename this","created_at":"2999-01-01T00:00:00Z"}]' > "$GH_DIR/comments.json"
mukiflow-ship ENG-1 > "$W/ship0.log" 2>&1; rc=$?
check "waits for approval (exit 3)"  test "$rc" = 3
check "PR watcher handled comment"   grep -q "pr comment" "$GH_LOG"
check "PR watcher fix pushed"        bash -c "git -C '$W/origin.git' log mukiflow/ENG-1 --format=%s | grep -q 'review fix'"
rm -f "$GH_DIR/comments.json"
jq '.reviewDecision="APPROVED"' "$GH_DIR/pr.json" > "$GH_DIR/t" && mv "$GH_DIR/t" "$GH_DIR/pr.json"
echo '[{"databaseId":1,"name":"ci","status":"completed","conclusion":"success"}]' > "$GH_DIR/runs.json"
LINEAR_API_KEY=lin_test MUKI_STATUS_DONE=Done MUKI_AUTO_MERGE=1 MUKI_HEALTH_URL=http://health.test MUKI_HEALTH_MINUTES=0 MUKI_SMOKE_CMD="test -f README" mukiflow-ship ENG-1 > "$W/ship1.log" 2>&1; rc=$?
check "ships (exit 0)"               test "$rc" = 0
check "merged by MUKIFLOW"           grep -q "pr merge" "$GH_LOG"
check "merged -> QA, verified -> Done" bash -c "grep -q 'linear-state s3' '$NOTIFY_LOG' && grep -q 'linear-state s4' '$NOTIFY_LOG'"
check "status done"                  test "$(cat "$MH/state/ENG-1.status")" = "done"
check "worktree cleaned"             test ! -d "$WT1"

section "mukiflow-ship: failure -> diagnosis -> revert PR"
jq '.state="MERGED"' "$GH_DIR/pr.json" > "$GH_DIR/t" && mv "$GH_DIR/t" "$GH_DIR/pr.json"
echo '[{"databaseId":2,"name":"ci","status":"completed","conclusion":"failure"}]' > "$GH_DIR/runs.json"
printf '%s\n' "$W/repo" > "$MH/state/ENG-6.repo"
STUB_CLASS=config MUKI_AUTO_REVERT=1 mukiflow-ship ENG-6 > "$W/ship2.log" 2>&1; rc=$?
check "failure exit 2"               test "$rc" = 2
check "diagnosis written"            grep -q "CLASS: config" .mukiflow/runs/ENG-6-diagnosis.md
check "status needs-you"             test "$(cat "$MH/state/ENG-6.status")" = needs-you
check "revert PR prepared"           grep -q "Revert ENG-6" "$GH_LOG"

# ------------------------------------------------------------------ watch + kill switch
section "mukiflow-watch + kill switch"
export LINEAR_API_KEY=lin_test MUKI_REPOS="ENG=$W/repo"
echo '{"data":{"viewer":{"assignedIssues":{"nodes":[{"identifier":"ENG-9","title":"Add thing","priority":2,"team":{"key":"ENG"},"labels":{"nodes":[{"name":"mukiflow"}]}},{"identifier":"OPS-1","title":"Infra","priority":1,"team":{"key":"OPS"},"labels":{"nodes":[]}}]}}}}' > "$CURL_DIR/issues.json"
mukiflow-watch --once > "$W/watch.log" 2>&1
check "picked up ENG-9"              wait_for 30 grep -qx waiting-plan "$MH/state/ENG-9.status"
check "unmapped team flagged"        test "$(cat "$MH/state/OPS-1.status")" = no-repo
check "status view lists tickets"    bash -c "mukiflow-status | grep -q ENG-9"
mukiflow-stop > /dev/null 2>&1
check "kill switch stops agents"     wait_for 15 bash -c "! kill -0 \$(cat '$MH/state/ENG-9.run.pid') 2>/dev/null"
check "run refuses while stopped"    bash -c "MUKI_TTY=/dev/null mukiflow-run ENG-10; [ \$? = 4 ]"
mukiflow-stop --resume >/dev/null
unset LINEAR_API_KEY MUKI_REPOS

# ------------------------------------------------------------------ report + eval
section "report + eval"
mukiflow-report --all > "$W/report.log" 2>&1
check "report: DORA"                 grep -q "Change failure rate" "$W/report.log"
check "report: deployments counted"  grep -q "Deployments (shipped tickets):  1" "$W/report.log"
check "report: feature comparison"   grep -q "graphify=false ponytail=" "$W/report.log"
check "report: usage by role"        grep -q "plan-review:" "$W/report.log"
mukiflow-eval ENG-1 > "$W/eval.log" 2>&1
check "eval scores a past ticket"    grep -q "ENG-1#1: 8/10" "$W/eval.log"
MUKI_EVAL_K=2 mukiflow-eval ENG-1 > "$W/eval2.log" 2>&1
check "eval pass@k"                  grep -q "pass@2: 1/1" "$W/eval2.log"

section "doctor + learn"
mukiflow-doctor > "$W/doctor.log" 2>&1
check "doctor reports"               grep -q "problem(s)" "$W/doctor.log"
check "doctor flags missing key"     grep -q "LINEAR_API_KEY empty" "$W/doctor.log"
echo "2026-12-05 repo ENG-1: new skill X - because repeated" > "$HOME/mukiflow-memory/proposals.md"
mukiflow-learn > "$W/learn.log" 2>&1
check "learn drafts a skill"         test -f "$MH/local/drafts/stub-skill/SKILL.md"
check "learn installs nothing"       test ! -e "$HOME/.claude/skills/mukiflow-stub-skill"
check "api-contract reviewer agent"  test -f "$HOME/.claude/agents/mukiflow-review-api-contract.md"

section "safety"
check "run refuses API key"          bash -c "! ANTHROPIC_API_KEY=x mukiflow-run ENG-11"
check "checks script standalone"     bash -c "cd '$W/repo' && mukiflow-checks origin/main | grep -q 'Summary'"

section "uninstall"
echo "my own note" >> "$W/repo/CLAUDE.local.md"
bash "$ROOT/uninstall.sh" --yes --repo "$W/repo" > "$W/uninstall.log" 2>&1
check "kit removed"                  test ! -d "$MH"
check "config backed up"             bash -c "ls '$HOME'/mukiflow-backup-*/config.env"
check "agents and skills removed"    bash -c "! ls '$HOME'/.claude/skills/mukiflow-* '$HOME'/.claude/agents/mukiflow-* 2>/dev/null"
check "other settings kept"          jq -e '.env.KEEP=="1" and (.env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS|not)' "$HOME/.claude/settings.json"
check "zshrc block removed"          bash -c "! grep -qs mukiflow '$HOME/.zshrc'"
check "repo cleaned"                 test ! -d "$W/repo/.mukiflow"
check "user lines in CLAUDE.local.md kept" bash -c "grep -qx 'my own note' '$W/repo/CLAUDE.local.md' && ! grep -q mukiflow '$W/repo/CLAUDE.local.md'"
check "memory kept by default"       test -d "$HOME/mukiflow-memory"

echo
echo "$PASSED passed, $FAILED failed"
[ "$FAILED" -eq 0 ]
