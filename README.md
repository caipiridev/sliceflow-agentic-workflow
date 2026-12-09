# agentic-workflow

My agentic development workflow for Claude Code, packaged as the Claude Code plugin **multipitch**: design with a bounded grilling architect, build slices test-first, review with fresh-context subagents, and a human approves at five fixed gates.

Why the name: a multi-pitch route is climbed one rope length at a time, with a belay station after each. Here a feature is built one slice (pitch) at a time, and a human gate (belay) follows each one. Formerly called `flow`; see `docs/upgrade-0.3.md` for moving a project over.

**Read the guide:** [docs/guide.md](docs/guide.md) (source of truth) · web version: `docs/site/index.html`, published as a private Claude artifact

## Install

```sh
# once per machine
claude plugin marketplace add <path-or-github-repo-of-this-repo>
claude plugin install multipitch@caipiridev-plugins

# once per project, inside Claude Code
/multipitch:init
```

Requires `jq` and `git`.

**Updating.** Bump `version` in `.claude-plugin/plugin.json` with every change: the plugin cache is keyed by version, so without a bump `claude plugin update` keeps the old copy. The marketplace is this working copy, so update with `main` checked out:

```sh
claude plugin marketplace update caipiridev-plugins
claude plugin update multipitch@caipiridev-plugins                 # user scope
claude plugin update multipitch@caipiridev-plugins -s project      # in projects that installed it for the project
```

Then restart Claude Code. Project-side changes between versions: `docs/upgrade-<version>.md`.

## Contents

| Path                 | What                                                                 |
| -------------------- | -------------------------------------------------------------------- |
| `skills/architect`   | `/multipitch:architect` — bounded grill, UX step, feature design (compact or full), critique, Gate 1 |
| `skills/build-slice` | `/multipitch:build-slice` — plan mode (Gate 2), test-first build           |
| `skills/review-slice`| `/multipitch:review-slice` — parallel reviewers, triage, Gate 3            |
| `skills/init`        | `/multipitch:init` — project profile, permissions, docs skeleton           |
| `agents/`            | `architecture-reviewer`, `code-reviewer`, `security-reviewer`, `ux-expert` (read-only; `ux-expert` with web research) |
| `hooks/`             | format + lint after edits, typecheck before stop (quality checks)    |
| `tests/`             | `guarantees.sh`: hook tests; `--live` checks the permission template with `claude -p` |
| `templates/`         | `multipitch.json`, `settings.json`, CLAUDE.md section, ADR and PR templates |
| `radar/`             | Weekly research routine: sources, log of evaluated items, reports (via PR) |
| `.github/workflows/radar-notify.yml` | Telegram message when the radar opens its PR (secrets `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`; manual test: `gh workflow run radar-notify.yml`) |

Project-specific facts (stack, paths, language, checks) live in each project's `.claude/multipitch.json`; protection rules in its `.claude/settings.json`.
