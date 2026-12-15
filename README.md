# sliceflow

An agentic development workflow, packaged as the Claude Code plugin **sliceflow**: design with a bounded grilling architect, build slices test-first, review with fresh-context subagents, and a human approves at five fixed gates.

Claude does the legwork: it explores, designs, writes code and tests, and runs the reviews. You make the decisions that matter, at fixed points that permission rules enforce, not just instructions. A feature is built one thin vertical slice at a time, each one planned, built, reviewed and approved on its own.

![sliceflow overview: idea, architect (what/why, UX, how), gate 1 design, plan, gate 2, build with hooks, review with up to four parallel reviewers, gate 3 commit and PR, CI, gate 4 merge, gate 5 deploy](docs/images/overview.svg)

<sub>One slice at a time. \*Only for features with a user interface. Slice reviewers run by risk: code always; architecture for critical and structural slices; security for critical slices and sensitive diffs; UX for UI slices.</sub>

**Read more:** [docs/guide.md](docs/guide.md) (the full guide, source of truth) · [sliceflow.caipiri.dev](https://sliceflow.caipiri.dev) (one-page overview; source in `docs/site/index.html`, published by `.github/workflows/pages.yml`)

## Why sliceflow

- **Gates that are enforced, not just requested.** You review the PR, and a secret scan must pass before anything is pushed (or, if you prefer, commit, push and PR each prompt); merge and deploy are denied. These are Claude Code permission rules, tested with real Claude runs (`plugins/sliceflow/tests/guarantees.sh --live`), with their known gaps documented.
- **Decisions you actually make.** What and why are asked without an AI recommendation. Every how-recommendation comes with its strongest counter-argument, the cost of being wrong and whether it is reversible. The decision log records whether you decided, accepted a recommendation or delegated, and a reviewer challenges the riskiest recommendation you accepted.
- **Fresh eyes judge.** Reviewers are read-only subagents that see the result and the design, never the conversation that produced them.
- **Process proportionate to risk.** Light, standard and critical tiers decide how much design and review a change gets; the gates stay the same.
- **Done means proven.** Every acceptance criterion has an ID and evidence from the current state. Missing evidence is shown as missing.
- **One lean design per feature** instead of a PRD, an RFC and a pile of ADRs.

## Install

```sh
# once per machine
claude plugin marketplace add caipiridev/sliceflow-agentic-workflow
claude plugin install sliceflow@caipiridev-plugins

# once per project, inside Claude Code (again after an update)
/sliceflow:init
```

Requires Claude Code, `git`, `jq`, the GitHub CLI `gh` (for the PR) and `gitleaks` (the template's secret scan before a push: if the scanner can't run, the push is blocked; set `ship.secretScan` to use another one). `/sliceflow:init` reads the stack, asks up to four questions and proposes the project profile (`.claude/sliceflow.json`), permission rules and docs folders. Restart Claude Code afterwards so the rules load.

Then check once that the protection works: reading `.env`, a lint error, a type error and `gh pr merge` must each be blocked or prompt. Add a `deny` rule for anything irreversible in your project.

Update later with `claude plugin marketplace update caipiridev-plugins` and `claude plugin update sliceflow@caipiridev-plugins`, then restart and run `/sliceflow:init` again in each project: it compares the project with the current templates and proposes only what is missing, on a branch of its own.

## Usage

```text
/sliceflow:architect "<feature idea>"
/clear
/sliceflow:build-slice docs/features/<slug>.md#A
```

1. `/sliceflow:architect` grills you on what and why, designs the feature, has it critiqued and cuts it into slices. You approve the design (Gate 1).
2. `/clear`, then `/sliceflow:build-slice` for the first slice. It asks its questions up front and proposes a plan (Gate 2), builds test-first, runs the reviewers and opens the PR, which you review (Gate 3).
3. You merge (Gate 4) and deploy (Gate 5). The next slice starts in a fresh session.

Design and build run in separate sessions on purpose: the feature design is the hand-over, so each slice starts from the written design instead of a long conversation.

Small, reversible change? Skip the design: `/sliceflow:build-slice "<what to change>"` (light tier, code review only). To review a branch on its own, run `/sliceflow:review-slice`.

## How it works

### Tiers: as much process as the risk needs

| Tier | When | Design | Slice reviewers |
| ---- | ---- | ------ | --------------- |
| **light** | Local, easily reversible; no data model or contract change, no high-risk topic | none; 1–3 criteria in the plan | code |
| **standard** | Normal features | architect, 2 question rounds, critique; compact design if ≤ 2 slices, no UX step, no ADR | code (+ architecture for structural slices, + security if triggered, + UX for UI slices) |
| **critical** | Auth, permissions, money, personal data, migrations, integrations, anything irreversible | architect, 4 rounds, critique; full design | code, architecture, security (+ UX for UI slices); second-model review offered |

Claude proposes the tier, you confirm. Only you can downgrade a high-risk change, and that is logged.

### Five human gates, and what enforces them

| Gate | Decision | Enforced by |
| ---- | -------- | ----------- |
| 1 | Design: what, why, slices | the skill stops and asks; no approval while a blocking question is open |
| 2 | Plan for one slice | plan mode: nothing is edited before approval |
| 3 | Commit, push, PR | default (`ship.confirm: "pr-only"`): you review the PR; a hook scans unpushed commits for secrets and blocks the push. Alternative (`"each"`): permission rules `ask` before each commit, push and PR |
| 4 | Merge | permission rules: `deny` (branch protection is the real wall) |
| 5 | Deploy, cloud changes | permission rules: `deny` (no production credentials in Claude's shell is the real wall) |

Permission rules match command text, so they are not a security boundary on their own. The [guide](docs/guide.md#what-is-actually-enforced) lists each protection, how it is tested and its residual risk.

**Never run a sliceflow project with `--dangerously-skip-permissions`:** `deny` rules still apply, but protected paths such as `.claude/` and `.git/` no longer prompt.

### One design per feature

| Part | Holds | Classic equivalent | Lifecycle |
| ---- | ----- | ------------------ | --------- |
| 1 · What and why | Problem with evidence, goals and non-goals, success signal, acceptance criteria | PRD | frozen at gate 1 |
| 2 · How | Solution outline, one-line decision log, slices | RFC (the comments come from the grill and the critics) | changes only through gate 1 |
| 3 · State | Current state (≤ 3 lines), open questions, review notes | – | changes freely |
| ADR | One hard-to-reverse decision, about a page | ADR | immutable |

**Compact** (standard, at most two slices, no UX step, no ADR): about one page. **Full**: under a size budget (default 15 KB).

### Who judges with fresh eyes

| Agent | Job | When |
| ----- | --- | ---- |
| `architecture-reviewer` | Decisions, boundaries, simplicity, slicing; challenges an accepted recommendation | design critique; critical and structural slices |
| `code-reviewer` | Correctness, tests; checks the builder's evidence as a claim | every slice |
| `security-reviewer` | The project's standard (default OWASP ASVS L2) | critical slices, sensitive diffs |
| `ux-expert` | Researches interaction patterns with sources; critiques the UX section; reviews UI slices | UX step, design critique, UI slices |

All reviewers have Read, Grep and Glob only (`ux-expert` also web search): no shell, no edits. They read a review package with the diff, the check results, the evidence and a verbatim excerpt of the design.

## What's in the plugin

| Path                 | What                                                                 |
| -------------------- | -------------------------------------------------------------------- |
| `plugins/sliceflow/` | **The plugin** (the only part that is installed or submitted): manifest, icon, README, and the folders below |
| ↳ `skills/architect` | `/sliceflow:architect`: bounded grill, UX step, feature design (compact or full), critique, Gate 1 |
| ↳ `skills/build-slice` | `/sliceflow:build-slice`: questions up front, plan mode (Gate 2), test-first build, then the review |
| ↳ `skills/review-slice` | `/sliceflow:review-slice`: parallel reviewers, triage, Gate 3        |
| ↳ `skills/init`      | `/sliceflow:init`: project profile, permissions, docs skeleton       |
| ↳ `agents/`          | `architecture-reviewer`, `code-reviewer`, `security-reviewer`, `ux-expert` |
| ↳ `hooks/`           | format + lint after edits, typecheck before stop (quality checks)    |
| ↳ `tests/`           | `guarantees.sh`: hook tests; `--live` checks the permission rules with real `claude -p` runs |
| ↳ `templates/`       | `sliceflow.json`, `settings.json`, CLAUDE.md section, ADR and PR templates |

Project-specific facts (stack, paths, language, checks) live in each project's `.claude/sliceflow.json`; protection rules in its `.claude/settings.json`. Formerly called `flow`; `docs/upgrade-0.3.md` moves a project over.

## Development

Bump `version` in `plugins/sliceflow/.claude-plugin/plugin.json` with every change: the plugin cache is keyed by version, so without a bump `claude plugin update` keeps the old copy. Run `plugins/sliceflow/tests/guarantees.sh` (free), `claude plugin validate plugins/sliceflow` and `claude plugin validate .` (marketplace) before a PR. When working from a local clone, `claude plugin marketplace add <path>` uses the working copy, so update with `main` checked out.

The rest of the repo is not part of the plugin:

| Path | What |
| ---- | ---- |
| `docs/` | Guide, upgrade notes, overview image, web version source |
| `radar/` | Weekly research routine: sources, log of evaluated items, reports (via PR) |
| `.github/workflows/radar-notify.yml` | Telegram message when the radar opens its PR (secrets `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`) |
| `.github/workflows/pages.yml` | Publishes `docs/site/index.html` to https://sliceflow.caipiri.dev on every merge to `main` |

## License

MIT, see [LICENSE](LICENSE).
