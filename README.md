# agentic-workflow

An agentic development workflow, packaged as the Claude Code plugin **sliceflow**: design with a bounded grilling architect, build slices test-first, review with fresh-context subagents, and a human approves at five fixed gates.

Why the name: a feature is built one thin vertical slice at a time, each one planned, built, reviewed and approved on its own. Formerly called `flow`; see `docs/upgrade-0.3.md` for moving a project over.

**Read the guide:** [docs/guide.md](docs/guide.md) (source of truth) · web version: `docs/site/index.html`, published as a private Claude artifact

## Install

```sh
# once per machine
claude plugin marketplace add tom42332/agentic-workflow   # or a local clone's path
claude plugin install sliceflow@caipiridev-plugins

# once per project, inside Claude Code
/sliceflow:init
```

Requires `jq` and `git`. Restart Claude Code after `/sliceflow:init` so the permission rules load.

## Usage

```text
/sliceflow:architect "<feature idea>"                   # grill, design, critique → Gate 1: approve the design
/clear
/sliceflow:build-slice docs/features/<slug>.md#A        # plan → Gate 2, then test-first build
/sliceflow:review-slice                                 # reviewers, fixes, commit message, PR text → Gate 3
# you merge (Gate 4) and deploy (Gate 5); next slice in a fresh session

/sliceflow:build-slice "<small, reversible change>"     # light change: no design, code review only
```

**Updating.** Bump `version` in `.claude-plugin/plugin.json` with every change: the plugin cache is keyed by version, so without a bump `claude plugin update` keeps the old copy. The marketplace is this working copy, so update with `main` checked out:

```sh
claude plugin marketplace update caipiridev-plugins
claude plugin update sliceflow@caipiridev-plugins                 # user scope
claude plugin update sliceflow@caipiridev-plugins -s project      # in projects that installed it for the project
```

Then restart Claude Code. Project-side changes between versions: `docs/upgrade-<version>.md`.

## Contents

| Path                 | What                                                                 |
| -------------------- | -------------------------------------------------------------------- |
| `skills/architect`   | `/sliceflow:architect` — bounded grill, UX step, feature design (compact or full), critique, Gate 1 |
| `skills/build-slice` | `/sliceflow:build-slice` — plan mode (Gate 2), test-first build           |
| `skills/review-slice`| `/sliceflow:review-slice` — parallel reviewers, triage, Gate 3            |
| `skills/init`        | `/sliceflow:init` — project profile, permissions, docs skeleton           |
| `agents/`            | `architecture-reviewer`, `code-reviewer`, `security-reviewer`, `ux-expert` (read-only; `ux-expert` with web research) |
| `hooks/`             | format + lint after edits, typecheck before stop (quality checks)    |
| `tests/`             | `guarantees.sh`: hook tests; `--live` checks the permission template with `claude -p` |
| `templates/`         | `sliceflow.json`, `settings.json`, CLAUDE.md section, ADR and PR templates |
| `radar/`             | Weekly research routine: sources, log of evaluated items, reports (via PR) |
| `.github/workflows/radar-notify.yml` | Telegram message when the radar opens its PR (secrets `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`; manual test: `gh workflow run radar-notify.yml`) |

Project-specific facts (stack, paths, language, checks) live in each project's `.claude/sliceflow.json`; protection rules in its `.claude/settings.json`.
