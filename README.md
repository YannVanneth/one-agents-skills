# one-agents-skills

Skills that make coding agents follow solid software-development practice.

| Skill | Use it for |
|---|---|
| [spec-driven-development](skills/spec-driven-development/SKILL.md) | Every feature or behavior change: spec → plan (system design, security, UX) → tasks → test-first implementation → verify against the spec |
| [implement-task](skills/implement-task/SKILL.md) | The implementer side: a cheaper model (any provider) builds one task card and reports in a fixed 6-line format |

## Plan on a mid-tier model, implement on a small one

1. On a mid-tier model (e.g. Sonnet), use spec-driven-development to write the spec,
   plan and **task cards**. The skill sizes the work into as few sessions as
   possible (each new session costs tens of thousands of tokens of overhead) and
   puts only human-confirmed decisions on the cards. Sonnet with the skill passed
   every planning check that native Opus failed, at about a third of the cost.
   A frontier model (Opus) may be worth it for unusual architecture or a very
   large codebase, which these tests don't cover.
2. The cards go to a cheaper model from any provider. Set it once in AGENTS.md or
   CLAUDE.md, e.g. `Implementer: codex / gpt-5-mini`. The planner dispatches:
   - **in Orca**: one worker per slice, parallel slices in child worktrees;
   - **with subagents** (Claude Code, OpenCode): one subagent per slice;
   - **anywhere else**: it gives you one line to paste into a new session:
     `Use the implement-task skill. Your task card: specs/006-credit-notes/tasks/S1.md`
3. The planner reviews each 6-line report and the diff, and runs the final verification.

## Install

**Every agent on your machine at once** (detects Claude Code, Codex, Gemini CLI,
Copilot, Cursor, OpenCode, Amp and more; shows the plan and asks first):

```bash
git clone https://github.com/YannVanneth/one-agents-skills && cd one-agents-skills
bash install.sh --dry-run   # see what it would do
bash install.sh
```

Claude Code gets the plugin with all companions. Other agents get the skill plus
the portable companions (superpowers, ponytail, frontend-design,
modern-web-guidance, graphify), pinned to reviewed commits; the script prints how
to add the two MCP companions (context7, playwright).

Security scan notes from the `skills` CLI (December 2026):
- **modern-web-guidance** (Google Chrome) is flagged CRITICAL by Snyk. The skill
  tells the agent to run `npx -y modern-web-guidance@latest`, so the code it runs
  is not covered by our commit pin.
- **graphify** has two low-severity Socket alerts, which look like a packaging
  defect.

Review both before use, or skip them with `--skill-only`.

Or install by hand:

**Claude Code** (as a plugin):

```
/plugin marketplace add anthropics/claude-plugins-official
/plugin marketplace add YannVanneth/one-agents-skills
/plugin install one-agents-skills@one-agents-skills
```

The first line is needed on a fresh Claude Code: the companions come from the
official marketplace, and the install fails without it. If you already have it,
the line does nothing.

**Claude Code** (personal skill, no plugin):

```bash
git clone https://github.com/YannVanneth/one-agents-skills
mkdir -p ~/.claude/skills
ln -s "$PWD/one-agents-skills/skills/spec-driven-development" ~/.claude/skills/
ln -s "$PWD/one-agents-skills/skills/implement-task" ~/.claude/skills/
```

**Any other coding agent** (Codex, Gemini CLI, GitHub Copilot, Cursor, OpenCode, Amp,
Windsurf, Cline, Kiro, Roo, Goose and ~60 more) with the open
[skills CLI](https://github.com/vercel-labs/skills), which knows each agent's skills folder:

```bash
npx skills add YannVanneth/one-agents-skills            # pick agents interactively
npx skills add YannVanneth/one-agents-skills -a codex -a gemini-cli -g   # or name them, global
```

## What gets installed with it

Installing the plugin also installs these, and the skill uses each one at the
matching phase:

| Plugin | Source | Used for |
|---|---|---|
| [superpowers](https://github.com/obra/superpowers) | Anthropic official marketplace | brainstorming, plans, TDD, verification |
| [context7](https://github.com/upstash/context7) | Anthropic official marketplace | current library docs while planning and coding |
| security-guidance | Anthropic official marketplace | security warnings on edits, security review |
| code-review | Anthropic official marketplace | multi-agent review of the diff |
| code-simplifier | Anthropic official marketplace | cleans up the changed code after tests pass (Claude Code only: it's a subagent, not a skill) |
| frontend-design | Anthropic official marketplace | UI design pass |
| [modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance) | Anthropic official marketplace | web best practices, accessibility, performance |
| playwright | Anthropic official marketplace | end-to-end checks of browser acceptance criteria |
| commit-commands | Anthropic official marketplace | commit, push and PR creation |
| claude-md-management | Anthropic official marketplace | keeps project conventions in CLAUDE.md |
| [ponytail](https://github.com/DietrichGebert/ponytail) | this marketplace (pinned commit) | smallest code that satisfies the spec |
| [graphify](https://github.com/Graphify-Labs/graphify) | this marketplace (pinned commit) | codebase knowledge graph for impact analysis |

The official ones come from Anthropic's `claude-plugins-official` marketplace. If
your Claude Code doesn't have it, add it first:
`/plugin marketplace add anthropics/claude-plugins-official`.

## Optional extras in this marketplace

Listed here so they install with one command, but not installed automatically.
If you install them, the skill uses them:

| Plugin | Install | How the skill uses it | Why optional |
|---|---|---|---|
| [mattpocock-skills](https://github.com/mattpocock/skills) | `/plugin install mattpocock-skills@one-agents-skills` | Its commands only run when you type them, so the agent suggests them at the right phase: `/grill-me` when there are many open questions, `/improve-codebase-architecture` before planning in hard-to-change code, `/triage` for incoming issues, `/to-spec` to publish a confirmed spec to your tracker | Great slash commands (`/grill-me`, `/to-spec`, `/improve-codebase-architecture`, `/triage`), but its auto-triggered `tdd`, `code-review` and `diagnosing-bugs` overlap with superpowers |
| [find-skills](https://github.com/vercel-labs/skills) | `/plugin install find-skills@one-agents-skills` | When a phase needs a companion skill that isn't installed, the agent searches for it and asks you before installing | Most-installed skill on skills.sh; lets the agent find and install more skills on request, so review what it installs |

Browser automation alternative to Playwright: [agent-browser](https://github.com/vercel-labs/agent-browser)
(`/plugin marketplace add vercel-labs/agent-browser`).

## Recommended, install yourself if they fit your stack

Not auto-installed because they need an account, a language toolchain, or a
specific service. All are in `claude-plugins-official`:

| Need | Plugin |
|---|---|
| Static security scanning (needs Semgrep login) | `semgrep` |
| Deep security audits (CC-BY-SA) | [trailofbits/skills](https://github.com/trailofbits/skills) — `/plugin marketplace add trailofbits/skills` |
| Type-aware code intelligence | `typescript-lsp`, `pyright-lsp`, `gopls-lsp`, `rust-analyzer-lsp` |
| Performance traces in Chrome | `chrome-devtools-mcp` |
| Issues and PRs on your forge | `github`, `gitlab` |
| Tickets | `linear`, `atlassian` |
| Production errors | `sentry` |
| Turning repeated mistakes into hooks | `hookify` |

Other agents (Codex, Gemini) only get the skill itself; it works without the
companions and uses them when they are present.

## Does it help? Measured results

Every scenario was run by a fresh agent with and without the skills, on the same
project, and scored by scripts in [tests/](tests/). Six planning scenarios:

| | Native agent, Opus 5.5 | Skill, Opus 5.5 | **Skill, Sonnet 5.5** |
|---|---|---|---|
| Quality checks passed | 15/27 | 27/27 | **27/27** |
| Total time | 435s | 440s | **216s** (−50%) |
| Billed tokens | 1.64M | 1.75M | **1.46M** (−11%) |
| Total API cost | $2.57 | $2.56 | **$0.98** (−62%) |

**With this skill, Sonnet does the planning job that native Opus gets wrong, at
about a third of the cost.** Without the skill, Sonnet makes the same mistakes as
native Opus: a guessable payment link, no alerting or rate limits, and no release
plan. The skill adds about $0.04 per task to a Sonnet run.

What keeps the cost low:
- **Fewer turns.** Every turn re-reads the whole conversation, so the skill
  reads files in batches and writes its documents in one pass.
- **Short documents.** Plans are capped at about 900 words, with one line per
  decision. Each fact lives in one file.
- **A mid-tier planner and a small-tier implementer.**

What the native agent missed:
- It shipped money rules nobody had confirmed.
- It wrote tests that copied the code's behavior instead of checking the spec.
- Its plans had a guessable payment link, no login rate limit, and no alert for a job that stops.
- Its release had no rollback plan.

The implementers (Sonnet 5.5 and Haiku 5.5) passed every hidden acceptance test.
Haiku did it at about 1/13 of Sonnet's cost.

Details, per-run time, tokens, cost, code quality and security:
[tests/results.md](tests/results.md). Reproduce with `tests/score.sh`,
`tests/metrics.sh` and `tests/cost.py`.

## How these skills are made

Each skill is written test-first: agents are run on realistic pressure scenarios
**without** the skill, their failures are recorded, the skill is written to fix
exactly those failures, and the scenarios are re-run **with** the skill until they pass.

## License

MIT, see [LICENSE.md](LICENSE.md). Companion plugins installed alongside keep their own licenses.
