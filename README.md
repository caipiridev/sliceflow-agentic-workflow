# agentic-workflow

My agentic development workflow for Claude Code, packaged as the plugin **flow**: design with a bounded grilling architect, build slices test-first, review with fresh-context subagents, and a human approves at five fixed gates.

**Read the guide:** [docs/guide.md](docs/guide.md) (source of truth) · web version: `docs/site/index.html`, published as a private Claude artifact

## Install

```sh
# once per machine
claude plugin marketplace add <path-or-github-repo-of-this-repo>
claude plugin install flow@agentic-workflow

# once per project, inside Claude Code
/flow:init
```

Requires `jq` and `git`.

**Updating.** Bump `version` in `.claude-plugin/plugin.json` with every change: the plugin cache is keyed by version, so without a bump `claude plugin update` keeps the old copy. The marketplace is this working copy, so update with `main` checked out:

```sh
claude plugin marketplace update agentic-workflow
claude plugin update flow@agentic-workflow                 # user scope
claude plugin update flow@agentic-workflow -s project      # in projects that installed it for the project
```

Then restart Claude Code. Project-side changes between versions: `docs/upgrade-<version>.md`.

## Contents

| Path                 | What                                                                 |
| -------------------- | -------------------------------------------------------------------- |
| `skills/architect`   | `/flow:architect` — bounded grill, UX step, feature design (compact or full), critique, Gate 1 |
| `skills/build-slice` | `/flow:build-slice` — plan mode (Gate 2), test-first build           |
| `skills/review-slice`| `/flow:review-slice` — parallel reviewers, triage, Gate 3            |
| `skills/init`        | `/flow:init` — project profile, permissions, docs skeleton           |
| `agents/`            | `architecture-reviewer`, `code-reviewer`, `security-reviewer`, `ux-expert` (read-only; `ux-expert` with web research) |
| `hooks/`             | format + lint after edits, typecheck before stop (quality checks)    |
| `tests/`             | `guarantees.sh`: hook tests; `--live` checks the permission template with `claude -p` |
| `templates/`         | `flow.json`, `settings.json`, CLAUDE.md section, ADR and PR templates |
| `radar/`             | Weekly research routine: sources, log of evaluated items, reports (via PR) |
| `.github/workflows/radar-notify.yml` | Telegram message when the radar opens its PR (secrets `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`; manual test: `gh workflow run radar-notify.yml`) |

Project-specific facts (stack, paths, language, checks) live in each project's `.claude/flow.json`; protection rules in its `.claude/settings.json`.
