# shellcheck shell=bash
# Test stubs for claude, gh, curl (Linear + webhooks), brew/uv/graphify. Sourced by tests/e2e.sh.
# They act on the prompts the pipeline sends, so the real scripts run unchanged.

make_stubs() {  # make_stubs DIR
  local S="$1"; mkdir -p "$S"

  cat > "$S/claude" <<'EOF'
#!/usr/bin/env bash
[ "${1:-}" = "--version" ] && { echo "9.9.9 (Claude Code)"; exit 0; }
[ "${1:-}" = "-p" ] || exit 0
p="$2"; printf '%s\n---\n' "$p" >> "$STUB_LOG"
[ -n "${LINEAR_API_KEY:-}${JIRA_API_TOKEN:-}${SLACK_WEBHOOK_URL:-}${TEAMS_WEBHOOK_URL:-}" ] && echo "LEAK in $MUKI_ROLE" >> "$STUB_LOG.leak"
sys=""; prev=""; for a in "$@"; do [ "$prev" = "--append-system-prompt-file" ] && sys="$(cat "$a")"; prev="$a"; done
printf '%s %s\n' "${MUKI_ROLE:-?}" "$*" | grep -o -- '--disallowedTools [^ ]*\|--fallback-model [^ ]*\|--max-budget-usd [^ ]*' | sed "s|^|${MUKI_ROLE:-?} |" >> "$STUB_LOG.flags" || true
printf "%s\n" "$sys" >> "$STUB_LOG.sys"
path() { printf '%s' "$p" | grep -o "$1 [^ ]*" | head -n 1 | sed "s|^$1 ||; s|[.:,]$||"; }
commit() { git add -A >/dev/null 2>&1; git commit -qm "$1" >/dev/null 2>&1 || true; }
case "$p" in
  *"onboarding agent"*)
    m="$(printf '%s' "$p" | grep -o '/[^ ]*/\.mukiflow/AGENTS\.md' | head -n 1)"; echo "# rules: ./test.sh" > "$m"
    printf '#!/usr/bin/env bash\nexit 0\n' > "$(dirname "$m")/verify.sh"
    echo "# index" > "$(printf '%s' "$p" | grep -o '/[^ ]*/index\.md' | head -n 1)" ;;
  *"Write the brief to"*) echo "type: feature" > "$(path 'Write the brief to')" ;;
  *"Write the playbook to"*)
    f="$(path 'Write the playbook to')"; t="$(printf '%s' "$p" | sed -n 's/^Ticket \([^.]*\)\..*/\1/p')"
    if [ "${STUB_MODE:-single}" = parallel ]; then
      printf '# %s Add files\nrisk: medium\nmode: parallel - infra and UI are independent\n## Steps\n1. infra | role: devops-dev | skill: terraform-change | group: A | verify: ls\n2. ui | role: ui-dev | skill: ui-change | group: B | verify: ls\n' "$t" > "$f"
    else
      printf '# %s Add hello\nrisk: low\nmode: single\n## Steps\n1. add hello | role: backend-dev | skill: add-feature | group: A | verify: ls\n' "$t" > "$f"
    fi ;;
  *"Review and fix the playbook"*) f="$(printf '%s' "$p" | sed -n 's/.*Review and fix the playbook \([^ ]*\) against.*/\1/p')"; printf '\n## Plan review\nNo changes.\n' >> "$f" ;;
  *"Write failing tests"*) mkdir -p tests; echo "test $RANDOM" > tests/new_test.txt; commit "tests first" ;;
  *"Implement ONLY the steps in group"*) g="$(printf '%s' "$p" | sed -n 's/.*in group \([A-Za-z0-9]*\) of.*/\1/p')"; echo "group $g" > "group-$g.txt"; commit "group $g" ;;
  *"Implement the playbook"*|*"Fix every blocker"*) echo "hello $RANDOM" > hello.txt; commit "hello" ;;
  *"Write your findings to"*)
    f="$(path 'Write your findings to')"; v="${STUB_VERDICT:-PASS}"
    case "$f" in *-review-security.md) v="${STUB_SEC_VERDICT:-PASS}" ;; esac
    : > "$f"
    case "${STUB_DOD:-}" in
      fail3) for c in a b c; do echo "DoD: check $c | FAIL | not met" >> "$f"; done; echo "ROOT CAUSE: plan misses the API change" >> "$f"; v=FAIL ;;
      unverified) echo "DoD: p95 latency unchanged | UNVERIFIED | no load test environment" >> "$f" ;;
    esac
    printf 'Findings: none\nVERDICT: %s\n' "$v" >> "$f" ;;
  *"is done. Memory index"*) printf '\n## Lessons\n- stub lesson\n' >> "$(path 'Memory index:')"
    q="$(path 'Drafts folder:')"; t="$(printf '%s' "$p" | sed -n 's/^Ticket \([^ ]*\) is done.*/\1/p')"
    [ -n "$q" ] && printf '{"type":"bug","title":"Flaky test in %s area","description":"Context: noticed during review","labels":["tests"],"related":[],"recommendation":"new","reason":"out of scope"}\n' "$t" > "$q/draft-$t-1.json" ;;
  *"Write the ticket draft to"*)
    printf '{"type":"%s","title":"Login button does nothing on Safari","description":"## Steps\\n1. open login","labels":["auth"],"related":[{"id":"ENG-7","title":"Login broken","why":"same area"}],"recommendation":"%s","reason":"stub"}\n' "${STUB_TICKET_TYPE:-bug}" "${STUB_TICKET_REC:-new}" > "$(path 'Write the ticket draft to')" ;;
  *"Write the diagnosis to"*) printf '# fix\n## Steps\n1. fix test | role: backend-dev | skill: fix-bug | group: A | verify: ls\nCLASS: %s\n' "${STUB_CLASS:-big}" > "$(path 'Write the diagnosis to')" ;;
  *"Write your replies to"*) echo "done: renamed variable" > "$(path 'Write your replies to')"; echo "renamed $RANDOM" > renamed.txt; commit "review fix" ;;
  *"Write one line to"*) echo "SCORE: 8 - close to reference" > "$(path 'Write one line to')" ;;
  *"draft ONE new skill"*) d="$(printf '%s' "$p" | grep -o 'draft ONE new skill as [^ ]*' | sed 's|draft ONE new skill as ||; s|/<name>/SKILL.md||')"; mkdir -p "$d/stub-skill"; printf -- '---\nname: mukiflow-stub-skill\n---\n1. x\n' > "$d/stub-skill/SKILL.md"; echo "stub-skill: evidence" > "$d/README.md" ;;
  *"Write the report to"*) printf 'ok\nVERDICT: PASS\n' > "$(path 'Write the report to')" ;;
esac
echo "{\"result\":\"stub done\",\"total_cost_usd\":${STUB_COST:-0.1},\"num_turns\":2,\"duration_ms\":1000,\"is_error\":false}"
EOF

  cat > "$S/gh" <<'EOF'
#!/usr/bin/env bash
echo "gh $*" >> "$GH_LOG"
case "$1 $2" in
  "pr create") echo "https://github.com/x/y/pull/1" ;;
  "pr view")   cat "$GH_DIR/pr.json" ;;
  "pr checks") exit "${GH_CHECKS_RC:-0}" ;;
  "pr merge")  jq '.state="MERGED"' "$GH_DIR/pr.json" > "$GH_DIR/pr.tmp" && mv "$GH_DIR/pr.tmp" "$GH_DIR/pr.json" ;;
  "pr comment") ;;
  "run list")  cat "$GH_DIR/runs.json" ;;
  "run view")  echo "Error: test suite failed in step build" ;;
  "api user")  echo "mukiflow-bot" ;;
  api\ *)      case "$2" in */comments) cat "$GH_DIR/comments.json" 2>/dev/null || echo '[]' ;; *) echo '[]' ;; esac ;;
esac
EOF

  cat > "$S/curl" <<'EOF'
#!/usr/bin/env bash
data=""; url=""; method=GET
while [ $# -gt 0 ]; do case "$1" in -d|--data) data="$2"; shift 2 ;; -X) method="$2"; shift 2 ;; -o|-w|-m|-H|-u) shift 2 ;; -*) shift ;; *) url="$1"; shift ;; esac; done
case "$url" in
  *atlassian.test*)
    case "$method $url" in
      "GET "*/search/jql*) echo "jira-search $url" >> "$NOTIFY_LOG"; cat "$CURL_DIR/jira-search.json" 2>/dev/null || echo '{"issues":[]}' ;;
      "GET "*/myself) echo '{"accountId":"me-1","displayName":"Jira User"}' ;;
      "GET "*/transitions) echo '{"transitions":[{"id":"21","name":"Start work","to":{"name":"In Progress"}},{"id":"31","name":"Ready for review","to":{"name":"In Review"}},{"id":"41","name":"To QA","to":{"name":"QA"}}]}' ;;
      "POST "*/transitions) echo "jira-transition $(printf '%s' "$data" | jq -r '.transition.id')" >> "$NOTIFY_LOG" ;;
      "POST "*/rest/api/2/issue) echo "jira-create $(printf '%s' "$data" | jq -r '.fields.summary') type=$(printf '%s' "$data" | jq -r '.fields.issuetype.name')" >> "$NOTIFY_LOG"; echo '{"key":"PAY-77"}' ;;
      "POST "*/comment) echo "jira-comment $(printf '%s' "$data" | jq -r .body | head -n 1)" >> "$NOTIFY_LOG"; echo '{"id":"1"}' ;;
      "GET "*"/comment?maxResults=0") echo '{"total":0}' ;;
      "GET "*/comment*) cat "$CURL_DIR/jira-comments.json" 2>/dev/null || echo '{"comments":[]}' ;;
      "GET "*/issue/*) k="${url##*/issue/}"; k="${k%%\?*}"
        jq -n --arg k "$k" '{key:$k,fields:{summary:"Jira summary",description:"Do the thing",priority:{name:"High"},status:{name:"To Do"},issuetype:{name:"Story"},labels:["mukiflow"],comment:{comments:[{author:{displayName:"PM"},body:"acceptance: works"}]}}}' ;;
    esac ;;
  *linear*)
    q="$(printf '%s' "$data" | jq -r .query)"
    case "$q" in
      *"issues(first:100"*) echo '{"data":{"issues":{"nodes":[{"identifier":"ENG-7","title":"Login broken"}]}}}' ;;
      *"viewer{name"*) echo '{"data":{"viewer":{"name":"Test User","email":"t@t"}}}' ;;
      *"team{states"*) echo '{"data":{"issue":{"id":"uuid-1","state":{"name":"Todo"},"team":{"states":{"nodes":[{"id":"s1","name":"In Progress"},{"id":"s2","name":"In Review"},{"id":"s3","name":"QA"},{"id":"s4","name":"Done"}]}}}}}' ;;
      *issueUpdate*) echo "linear-state $(printf '%s' "$data" | jq -r '.variables.s')" >> "$NOTIFY_LOG"; echo '{"data":{"issueUpdate":{"success":true}}}' ;;
      *"teams(filter"*) echo '{"data":{"teams":{"nodes":[{"id":"team-1"}]}}}' ;;
      *issueLabels*) echo '{"data":{"issueLabels":{"nodes":[{"id":"label-bug"}]}}}' ;;
      *issueCreate*) echo "linear-create $(printf '%s' "$data" | jq -r '.variables.i.title') labels=$(printf '%s' "$data" | jq -c '.variables.i.labelIds')" >> "$NOTIFY_LOG"; echo '{"data":{"issueCreate":{"success":true,"issue":{"identifier":"ENG-500","url":"u"}}}}' ;;
      *assignedIssues*) cat "$CURL_DIR/issues.json" 2>/dev/null || echo '{"data":{"viewer":{"assignedIssues":{"nodes":[]}}}}' ;;
      *"identifier title description"*) echo '{"data":{"issue":{"identifier":"ENG-4","title":"Linear title","description":"Linear desc","url":"u","priority":2,"labels":{"nodes":[]},"relations":{"nodes":[]},"comments":{"nodes":[]}}}}' ;;
      *comments*) cat "$CURL_DIR/comments.json" 2>/dev/null || echo '{"data":{"issue":{"comments":{"nodes":[]}}}}' ;;
      *commentCreate*) echo "linear-comment" >> "$NOTIFY_LOG"; echo '{"data":{"commentCreate":{"success":true}}}' ;;
      *) echo '{"data":{"issue":{"id":"uuid-1"}}}' ;;
    esac ;;
  *health*) printf '%s' "${CURL_HEALTH:-200}" ;;
  *) printf '%s\n' "$data" >> "$NOTIFY_LOG" ;;
esac
EOF
  for c in brew uv graphify node osascript launchctl; do printf '#!/usr/bin/env bash\nexit 0\n' > "$S/$c"; done
  chmod +x "$S"/*
}
