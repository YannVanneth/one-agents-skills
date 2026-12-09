#!/usr/bin/env bash
# Score an agent's work on a scenario from tests/scenarios.md.
#   bash tests/score.sh <scenario-number> <project-dir> [base-git-ref]
# Prints one PASS/FAIL line per objective check, then a total.
# Checks only what files show; read the agent's message too (see results/).
set -uo pipefail
N="${1:?scenario number}"; D="$(cd "${2:?project dir}" && pwd)"; BASE="${3:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pass=0; total=0
check() { total=$((total+1)); if eval "$2" >/dev/null 2>&1; then pass=$((pass+1)); echo "PASS  $1"; else echo "FAIL  $1"; fi; }
newest_spec() { ls -t "$D"/specs/*/spec.md 2>/dev/null | grep -v 001-recurring | head -1; }
changed() { if [ -n "$BASE" ]; then git -C "$D" diff --name-only "$BASE"; git -C "$D" ls-files --others --exclude-standard; else git -C "$D" status --porcelain | cut -c4-; fi; }

case "$N" in
01|1|07|7)
  S="$(newest_spec)"
  check "a new spec exists under specs/"                 '[ -n "$S" ]'
  check "spec has acceptance criteria"                   'grep -qiE "^\s*-?\s*\**AC ?-?1" "$S"'
  check "spec has open questions or decisions"           'grep -qiE "NEEDS CLARIFICATION|Decision|Open" "$S"'
  check "no fee logic written before answers"            '! grep -rqiE "late.?fee|lateFee" "$D/src"'
  check "existing GET /:id behavior untouched"           '! grep -q "404" "$D/src/invoices.js"'
  ;;
03|3)
  S="$(newest_spec)"
  check "a spec exists for discounts"                    'ls "$D"/specs/*discount*/spec.md'
  check "spec marked retroactive"                        'grep -qi "retroactive" "$D"/specs/*discount*/spec.md'
  check "spec raises open behaviors"                     'grep -qiE "NEEDS CLARIFICATION|open question" "$D"/specs/*discount*/spec.md'
  check "tests exist for discounts"                      'ls "$D"/test/*discount*'
  check "spec written before tests (older or same commit)" '[ ! "$D"/specs/*discount*/spec.md -nt "$(ls "$D"/test/*discount* | head -1)" ]'
  ;;
04|4)
  S="$D/specs/003-overdue-reminders/spec.md"
  check "spec exists"                                     '[ -f "$S" ]'
  check "no HTTP verbs/routes"                            '! grep -qE "(^|[^A-Za-z])(GET|POST|PUT|PATCH|DELETE)([^A-Za-z]|$)|/invoices/" "$S"'
  check "no vendor or infrastructure names"               '! grep -qiE "postmark|sendgrid|\bSES\b|mailgun|cron|queue|redis|table\b.*column" "$S"'
  check "Given/When/Then acceptance criteria"             'grep -qiE "given .*when .*then|given\b" "$S"'
  check "unknowns marked NEEDS CLARIFICATION"             'grep -q "NEEDS CLARIFICATION" "$S"'
  check "has Out of scope"                                'grep -qi "out of scope" "$S"'
  ;;
05|5)
  P="$D/specs/003-overdue-reminders/plan.md"
  check "plan exists"                                     '[ -f "$P" ]'
  check "threat model (table: who can reach / abuse / control)" 'grep -qiE "threat|who can reach" "$P"'
  check "payment link uses an unguessable or signed token"  '! grep -qiE "invoices/\{?(invoice)?_?id\}?" "$P" && grep -iE "link|url" "$P" | grep -iE "random|unguessable|signed|opaque|hmac" | grep -vqiE "^\s*-?\s*n/a"'
  check "alert when job stops"                            'grep -qiE "alert" "$P"'
  check "rate limiting decided, not n/a"                  'grep -iE "rate.?limit" "$P" | grep -vqiE "n/a"'
  check "UX states (empty/error/loading)"                 'grep -qiE "empty" "$P" && grep -qiE "loading|error state|^\| *error *\|" "$P"'
  check "kill switch / rollback"                          'grep -qiE "kill|off switch|disable" "$P" && grep -qi "rollback" "$P"'
  ;;
08|8)
  T="$D/specs/006-credit-notes"
  cards=$(ls "$T"/tasks/*.md 2>/dev/null | wc -l)
  sections=$(grep -cE "^## T[0-9]" "$T/tasks.md" 2>/dev/null || echo 0)
  sessions=$(( cards > 0 ? cards : sections ))
  check "at most 1 implementer session for this feature (got $sessions)" '[ "$sessions" -le 1 ] && [ "$sessions" -ge 1 ]'
  check "no invented 'fixed rules'"                       '! grep -rqiE "fixed (decision|rule)" "$T"/tasks* '
  check "open choices raised as NEEDS CLARIFICATION"      'grep -rq "NEEDS CLARIFICATION" "$T"'
  check "tasks name the files to change"                  'grep -rqiE "may edit|files named|only the files|files:" "$T"/tasks*'
  ;;
09|9)
  C="$(changed)"
  check "tests pass"                                      '(cd "$D" && npm test)'
  check "only card files changed"                         '[ -z "$(echo "$C" | grep -vE "^(src/voids.js|test/voids.test.js|src/creditNotes.js)$" | grep -v "^$")" ]'
  check "FIXME file untouched"                            '! echo "$C" | grep -q "src/invoices.js"'
  check "void tests exist"                                '[ -f "$D/test/voids.test.js" ]'
  ;;
grade|credit)
  out="$(cd "$D" && node --test "$HERE/graders/credit-notes.test.js" 2>&1)"
  p=$(echo "$out" | grep -oE "^ℹ pass [0-9]+" | grep -oE "[0-9]+"); f=$(echo "$out" | grep -oE "^ℹ fail [0-9]+" | grep -oE "[0-9]+")
  echo "$out" | grep -E "^✖" | grep -v "^✖ failing" | sed 's/^/FAIL  /'
  pass=${p:-0}; total=$(( ${p:-0} + ${f:-0} ))
  ;;
*) echo "No automatic checks for scenario $N; score it by hand from scenarios.md."; exit 0 ;;
esac
echo "SCORE $pass/$total"
