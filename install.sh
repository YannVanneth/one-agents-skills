#!/usr/bin/env bash
# Install one-agents-skills into every AI coding agent on this machine.
#
#   bash install.sh                 # detect agents, show the plan, ask, install
#   bash install.sh --dry-run       # only print what would run
#   bash install.sh --yes           # no confirmation prompt
#   bash install.sh --agents "codex gemini-cli"   # choose agents yourself
#   bash install.sh --skill-only    # only spec-driven-development, no companions
#
# Claude Code gets the plugin (which installs all companions as dependencies).
# Every other agent gets the skills through the open `skills` CLI
# (https://github.com/vercel-labs/skills), pinned to reviewed commits.
set -euo pipefail

SOURCE="${ONE_AGENTS_SKILLS_SOURCE:-YannVanneth/one-agents-skills}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "$DIR/skills/spec-driven-development/SKILL.md" ] && SOURCE="$DIR"

DRY=0 YES=0 SKILL_ONLY=0 AGENTS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --yes|-y) YES=1 ;;
    --skill-only) SKILL_ONLY=1 ;;
    --agents) AGENTS="$2"; shift ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

# Portable companions: "<source>@<commit>|<skill names>". Bump commits after review.
COMPANIONS=(
  "obra/superpowers@22f0b463e7a5e579904dd6211a520321035526f7|*"
  "DietrichGebert/ponytail@ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10|ponytail"
  "anthropics/skills@c82f95bc9d46711013adb11f692bcd915f559ce0|frontend-design"
  "GoogleChrome/modern-web-guidance@9eb7c2884b645e85d6da1731fcaa96f5146f01a6|modern-web-guidance"
  "Graphify-Labs/graphify@0d369afe6710eb9dd22366fcca1ee28024083235|graphify"
)

# Detect agents by their CLI. Format: "<command>:<skills CLI agent id>".
if [ -z "$AGENTS" ]; then
  for pair in codex:codex gemini:gemini-cli opencode:opencode copilot:github-copilot \
              cursor-agent:cursor amp:amp windsurf:windsurf goose:goose kiro-cli:kiro-cli \
              qwen:qwen-code droid:droid cline:cline crush:crush junie:junie; do
    command -v "${pair%%:*}" >/dev/null 2>&1 && AGENTS="$AGENTS ${pair##*:}"
  done
fi
AGENTS="$(echo "$AGENTS" | xargs -n1 2>/dev/null | sort -u | xargs || true)"
HAS_CLAUDE=0; command -v claude >/dev/null 2>&1 && HAS_CLAUDE=1

PLAN=()
if [ "$HAS_CLAUDE" = 1 ]; then
  PLAN+=("claude plugin marketplace add anthropics/claude-plugins-official")  # dependencies live here
  PLAN+=("claude plugin marketplace add $SOURCE")
  PLAN+=("claude plugin install one-agents-skills@one-agents-skills")
fi
if [ -n "$AGENTS" ]; then
  AFLAGS=""; for a in $AGENTS; do AFLAGS="$AFLAGS -a $a"; done
  PLAN+=("npx -y skills add $SOURCE --skill spec-driven-development --skill implement-task -g$AFLAGS -y")
  if [ "$SKILL_ONLY" = 0 ]; then
    for c in "${COMPANIONS[@]}"; do
      PLAN+=("npx -y skills add ${c%%|*} --skill '${c##*|}' -g$AFLAGS -y")
    done
  fi
fi

if [ ${#PLAN[@]} -eq 0 ]; then
  echo "No supported coding agent found. Use --agents \"<ids>\" (see https://github.com/vercel-labs/skills/blob/main/docs/agents.md)."
  exit 1
fi

echo "Source: $SOURCE"
echo "Claude Code: $([ "$HAS_CLAUDE" = 1 ] && echo "yes (plugin + all companions)" || echo "not found")"
echo "Other agents: ${AGENTS:-none}"
echo; echo "Will run:"; printf '  %s\n' "${PLAN[@]}"; echo

[ "$DRY" = 1 ] && exit 0
if [ "$YES" = 0 ]; then
  read -r -p "Proceed? [y/N] " ans
  case "$ans" in y|Y|yes) ;; *) echo "Cancelled."; exit 0 ;; esac
fi
for cmd in "${PLAN[@]}"; do echo "+ $cmd"; eval "$cmd"; done

if [ -n "$AGENTS" ] && [ "$SKILL_ONLY" = 0 ]; then
  cat <<'EOF'

Done. Two companions are MCP servers; add them in each agent's MCP settings if you want them:
  context7   : npx -y @upstash/context7-mcp      (current library docs)
  playwright : npx -y @playwright/mcp@latest     (browser checks of acceptance criteria)
graphify also needs its CLI:  uv tool install graphifyy   (or: pip install graphifyy)
EOF
fi
