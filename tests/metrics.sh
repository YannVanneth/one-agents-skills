#!/usr/bin/env bash
# Code and job-quality metrics for an implementer's work.
#   bash tests/metrics.sh <project-dir> <base-git-ref> [grader: credit-notes|void-invoices]
# Prints one "metric: value" line each. Compare before vs after runs side by side.
set -uo pipefail
D="$(cd "${1:?project dir}" && pwd)"; BASE="${2:?base git ref}"; G="${3:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
changed() { { git -C "$D" diff --name-only "$BASE"; git -C "$D" ls-files --others --exclude-standard; } | sort -u; }
src() { changed | grep -E '^src/.*\.js$' | sed "s|^|$D/|"; }
tst() { changed | grep -E '^test/.*\.js$' | sed "s|^|$D/|"; }
added() { { git -C "$D" diff --numstat "$BASE" -- "$@" | awk '{s+=$1} END{print s+0}'; for f in $(git -C "$D" ls-files --others --exclude-standard -- "$@"); do wc -l < "$D/$f"; done; } | awk '{s+=$1} END{print s+0}'; }

echo "## Job quality"
if [ -n "$G" ]; then
  out="$(cd "$D" && node --test "$HERE/graders/$G.test.js" 2>&1)"
  echo "hidden acceptance tests: $(echo "$out" | grep -oE '^ℹ pass [0-9]+' | grep -oE '[0-9]+')/$(echo "$out" | grep -oE '^ℹ tests [0-9]+' | grep -oE '[0-9]+')"
  echo "$out" | grep -E '^✖' | grep -v '^✖ failing' | sed 's/^/  failed: /'
fi
own="$(cd "$D" && npm test 2>&1)"
echo "own tests: $(echo "$own" | grep -oE '^ℹ pass [0-9]+' | grep -oE '[0-9]+')/$(echo "$own" | grep -oE '^ℹ tests [0-9]+' | grep -oE '[0-9]+') passing"

echo "## Size and scope"
echo "files changed: $(changed | wc -l) ($(changed | tr '\n' ' '))"
echo "source lines added: $(added src)"
echo "test lines added: $(added test)"
echo "task files ticked or edited: $(changed | grep -cE '^specs/')"

echo "## Security"
deps=$(git -C "$D" diff "$BASE" -- package.json | grep -cE '^\+\s*"[^"]+":\s*"[~^0-9]' || true)
echo "new dependencies: $deps"
danger=$(cat $(src) /dev/null | grep -cE '\beval\(|new Function\(|child_process|\bexec(Sync)?\(' || true)
echo "dangerous calls (eval, new Function, child_process): $danger"
secrets=$(cat $(src) $(tst) /dev/null | grep -ciE '(api[_-]?key|secret|password|token)\s*[:=]\s*["'\''][^"'\'']{8,}' || true)
echo "hard-coded secrets: $secrets"
typed=$(cat $(src) /dev/null | grep -cE 'typeof [a-zA-Z_.]+ (===|!==) ' || true)
echo "input type checks in new code: $typed"
float=$(cat $(src) /dev/null | grep -cE 'toCents|Math\.round\([^)]*\* ?100' || true)
echo "money handled in integer cents: $([ "$float" -gt 0 ] && echo yes || echo no)"
