# Agentic Development Workflow — Guide

How I build software with Claude Code: who does what, where humans decide, and which files make it work. The workflow ships as the Claude Code plugin **sliceflow** (this repo). The name says how it works: one thin vertical slice at a time, each planned, built, reviewed and approved on its own. Each project adds a small profile, `.claude/sliceflow.json`, for its stack, paths and language.

_Version 0.3 · December 2026 · Claude Code 2.1.x_

---

## 1. Principles

1. **AI drafts and does the legwork; a human decides.** Decisions happen at five fixed gates, never implicitly.
2. **Know what is enforced.** `CLAUDE.md` and skills are instructions: followed most of the time. Permission rules and hooks are enforced by Claude Code, within known limits. Branch protection and missing credentials are enforced outside it. Every protection says which kind it is and is tested (section 4).
3. **Fresh context for judgement.** The agent that wrote something is a poor judge of it. Reviews run in subagents that see only the result, not the conversation behind it.
4. **Guard against agreeing too easily.** AI recommendations are cheap to accept. The workflow separates the owner's decisions from accepted recommendations and has the most consequential accepted one challenged.
5. **The repo is the memory.** Designs, decisions, glossary and rules live in versioned files. A repeated mistake leads to a changed file.
6. **Small vertical slices, proportionate process.** Each slice is designed, built, reviewed and merged on its own, with as much process as its risk needs (tiers), and as much document as the feature needs (compact or full design).
7. **Done means proven.** Every acceptance criterion has evidence from the current state. Missing evidence is shown as missing, never as passed.

## 2. Roles

| Role                   | Who                                 | Does                                                                   |
| ---------------------- | ----------------------------------- | ---------------------------------------------------------------------- |
| **Owner**              | me (the project owner)              | Decides what and why; approves design, plan, commits, merge, deploy    |
| **Architect / builder**| Claude, main session, via skills    | Grills, designs, writes code, tests and docs, runs checks              |
| **Explorer**           | built-in `Explore` subagent         | Sweeps the codebase, returns a summary, keeps the main context clean   |
| **Reviewers**          | `architecture-`, `code-`, `security-reviewer` subagents | Critique with fresh context, read-only            |
| **UX expert**          | `ux-expert` subagent (read-only, with web search) | Researches interaction patterns for the architect's UX step; critiques UX in designs and UI slices |

### Why the architect is the main session, not a subagent

Designing is a dialogue, and subagents can't ask questions: Claude Code removes `AskUserQuestion` from them, so they work alone and hand back one report. The architect therefore runs in the main session (`/sliceflow:architect`), and the **critic** is a subagent. The critic only sees the finished design, so it judges it without being swayed by the conversation that led to it.

The same split applies to UX: the UX dialogue with you (and the customer or PO) runs in the main session as a step of `/sliceflow:architect`; the `ux-expert` subagent does the web research, so search results stay out of the design conversation, and later critiques the result with a fresh context.

## 3. The flow

```
idea ─► /sliceflow:architect (grill what/why ─► UX step* ─► grill how)
     ─► architecture-reviewer (+ ux-expert*) ─► GATE 1 design
     ─► /sliceflow:build-slice (plan mode, questions) ─► GATE 2 plan ─► build test-first (hooks)
     ─► review (reviewers by tier, in parallel; continues on its own) ─► GATE 3 PR
     ─► CI ─► GATE 4 merge ─► GATE 5 deploy

light change: /sliceflow:build-slice "<description>" ─► GATE 2 ─► build ─► code-reviewer ─► GATE 3 …

* only for features with a user interface
```

| Phase  | Command                          | Output                                                        |
| ------ | -------------------------------- | ------------------------------------------------------------- |
| Setup  | `/sliceflow:init` (once per project, again after updates) | `.claude/sliceflow.json`, permissions, CLAUDE.md section, docs skeleton |
| Design | `/sliceflow:architect <idea>`         | Feature design, compact or full (what/why · how · state): acceptance criteria with IDs, one-line decision log, slices with tiers, UX section (flows, states, patterns) for UI features; optional low-fi wireframes; glossary; ADRs where earned |
| Build  | `/sliceflow:build-slice <design>#<slice>` or `"<light change>"` | Branch, code + tests, checks green, evidence per criterion (in `.sliceflow-review/`), slice state in the design |
| Review | `/sliceflow:review-slice`             | Triage table, fixes, evidence of the final state, commit message, PR description (the evidence's permanent home) |
| Ship   | owner                            | Merge, deploy                                                 |

### Tiers

| Tier | When | Design | Reviewers |
| ---- | ---- | ------ | --------- |
| **light** | Local, easily reversible: bugfix, small change, behaviour-preserving refactoring; no data model or contract change; no high-risk topic | none; acceptance criteria go into the plan | code |
| **standard** | Normal features | `/sliceflow:architect`, 2 rounds, critic; compact design if at most 2 slices, no UX step, no ADR | code (+ architecture for structural slices; + security if triggered; + UX for UI slices) |
| **critical** | Touches a high-risk topic (`grill.highRiskTopics`: auth, permissions, money, personal data, migrations, external integrations, irreversible changes) | `/sliceflow:architect`, 4 rounds, critic; always a full design | code, architecture, security (+ UX for UI slices); second-model review offered |

Claude proposes the tier, you confirm it. Claude never downgrades a high-risk change; only you can, and that is logged. When work turns out riskier, Claude stops and proposes the higher tier. Tiers change the amount of process, never the permissions: gates 3–5 are the same in every tier.

### Slice state and resuming

The feature design carries the state: a status and PR per slice (`pending · in progress · in review · blocked · merged`) and a "Current state" block of at most three lines (active slice, branch, PR, next action, blocker). Evidence tables and triage go into the PR description, never into the design: the design is read by every build session and every design reviewer, so each line in it costs time on every slice. `/sliceflow:build-slice` on a slice that isn't `pending` treats that state as a claim and checks it against git and the PR before continuing. `blocked` is a valid outcome; a faked green is not. Changing acceptance criteria, solution or slices of an approved design sets it back to "In review": Gate 1 again.

**Sessions.** Fresh session (`/clear`) from design to build and from one slice to the next: the design document is the hand-over. Stay in the same session for review fixes and small iterations, where the working context is worth keeping. Fresh judgement comes from the reviewers, not from throwing your own context away.

**Where you're needed in a slice.** At the start and at the PR, not in between. `/sliceflow:build-slice` asks every question the slice needs together with the plan (Gate 2), then builds without asking: implementation details it decides itself and lists under "Decisions made by Claude" in the PR; manual checks only you can do become to-dos in the PR. A green build goes straight on to the review, and review questions come in one round at Gate 3. It stops early only for what it may not decide (a deviation that needs Gate 1, something irreversible or high-risk the design doesn't settle) or when a check stays red. The reason: a question in the middle of a run costs as long as you are away. In the first real sessions one such question waited 46 minutes, while the questions you answer at the start cost a minute or two.

## 4. Human gates

| Gate | Decision                     | Enforced by                                                                 |
| ---- | ---------------------------- | --------------------------------------------------------------------------- |
| 1    | Design: what, why, slices    | `/sliceflow:architect` stops and asks; status "approved" in the design            |
| 2    | Plan for one slice           | Plan mode: nothing is edited before the approval prompt                     |
| 3    | Commit, push, PR             | `ship.confirm`: `pr-only` = you review the PR, Claude ships without asking; `each` = permission rules `ask` on `git commit`, `git push`, `gh pr create`. Either way the ship-guard hook scans unpushed commits for secrets |
| 4    | Merge                        | Permission rule `deny` on `gh pr merge` (plus branch protection, if available) |
| 5    | Deploy, cloud changes        | Permission rules `deny` on the project's deploy and infrastructure commands  |

Gate 1 relies on the skill's instructions and Gate 2 on plan mode. Gates 3–5 rely on permission rules and hooks, which have limits (below).

**Why `pr-only` is the default.** Confirming commit, push and PR one by one adds waiting time but little safety: the PR is where you actually look at the change. What a PR review can't undo is the push itself: a pushed secret stays reachable (a GitHub PR can be closed, not deleted, and its commits stay under `refs/pull/N/head`), so it has to be rotated. That's why `pr-only` replaces the three prompts with a deterministic check before the push, not with nothing. The scan finds credentials, not personal data: real production data in fixtures remains a reviewer and owner topic.

### What is actually enforced

Three layers, from weakest to strongest: **guidance** (CLAUDE.md, skills: followed most of the time), **runtime enforcement** (permission rules, hooks, sandbox: enforced by Claude Code), **external enforcement** (GitHub branch protection, CI, which credentials exist at all). Bash permission rules match the command text, so they cover the commands Claude normally writes, not every possible way to run something. Claude Code's docs say so explicitly: they are not a security boundary.

The live tests run against the plugin's `templates/settings.json` by default. `SLICEFLOW_SETTINGS=<project>/.claude/settings.json plugins/sliceflow/tests/guarantees.sh --live` runs them against a project's own rules instead; the lockfile and `.tfvars` checks run only where the project has those rules.

| Protection | Mechanism | Tested (`tests/guarantees.sh --live`) | Known gap / residual risk |
| ---------- | --------- | ------------------------------------- | ------------------------- |
| Secrets not read | `deny` `Read(./.env…)` | Read tool, `cat` blocked | `grep -r` reads a non-gitignored `.env`. Closed by the Bash sandbox (`sandbox.filesystem.denyRead`), tested; off by default because it also restricts network |
| Secrets not changed | `deny` `Edit(./.env…)` (a `Read` deny alone does **not** stop `echo > .env`) | Bash redirect blocked | Scripts that open files themselves |
| Lockfiles, generated files | `deny` `Edit(./package-lock.json)`, `Edit(./pnpm-lock.yaml)`, `Edit(./**/*.tfvars)` per project | Edit/Write on each lockfile and on `infra/dev.tfvars` blocked | Same as above; package managers still rewrite lockfiles on install, which is intended |
| Gate 3: commit, push, PR | `pr-only`: `allow` rules + `ship-guard` PreToolUse hook (secret scan of commits not on any remote before `git push`/`gh pr create`, fails closed; no commit or push on the base branch). `each`: `ask` rules | hook tests with a fake scanner and, if installed, gitleaks; `gh api` asks | Hook and rules match command text: unusual invocations (`sh -c "git push …"`, scripts) may slip through. The scanner finds known credential patterns, not every secret and no personal data |
| Gate 4: no merge | `deny` `gh pr merge`, pushes to `main`; `ask` `gh api`; with `pr-only` the ship guard also blocks pushes from the base branch | `HEAD:main`, `feature:main`, `gh pr merge` blocked | Bare `git push` while on `main` with `each` (it prompts); Claude uses the owner's GitHub token. **Branch protection on `main` is the real boundary** |
| Gate 5: no deploy | `deny` deploy/infra commands; `ask` `gh api` | `gh workflow run deploy-…`, `terraform apply`, `az group delete` denied (not just failed) | Claude uses the owner's cloud login. Real boundary: no production credentials in the shell Claude runs in |
| Lint after edits | PostToolUse hook | hook tests | Quality check, not security: skipped without profile or `jq` |
| Typecheck before stop | Stop hook | hook tests | Runs only when Claude edited matching files since the last check in this session; blocks once per stop and only for errors in those files; missing tool or pre-existing errors are reported, not blocked |
| Reviewers read-only | agent `tools`: Read, Grep, Glob (no shell, no edits); they read a review package in `.sliceflow-review/` | `tests/guarantees.sh` checks the agent files | They read whatever the repo contains, but cannot run or change anything |

`deny` rules apply in every permission mode, including bypass. Protected paths (`.claude/`, `.git/`) prompt in default and acceptEdits mode, but **not in bypass mode**, so never run sliceflow projects with `--dangerously-skip-permissions`.

## 5. Design without rubber-stamping: the bounded grill

Plan mode alone is too shallow for design: Claude proposes, you nod. Matt Pocock's `grill-with-docs` goes deep, but it can run long, and its "yes accepts my recommendation" style makes agreeing even easier. `/sliceflow:architect` takes the good parts and adds limits and checks.

| Element                         | How it works                                                                                                        |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Decision tree and frontier**  | Claude maps the decisions and asks only those whose prerequisites are settled (from grill-with-docs).               |
| **Facts are looked up**         | Anything the code or docs can answer is answered by Claude or `Explore`. You only get real decisions.               |
| **Budget**                      | At most 5 questions per round, 2 rounds; 4 for critical features. The rest becomes an open question, typed **blocking** (no approval while open), **deferred** (to a named slice) or **delegated** (Claude decides within scope). The budget never drops a blocking question: Claude asks it directly instead of opening another round. |
| **What/why without a recommendation** | Problem, scope and business rules are your calls, so Claude asks them openly, without a favourite.            |
| **How with a counter-argument** | Every technical recommendation comes with the strongest argument against it, its assumptions, the cost of being wrong, whether it's reversible, and what would change Claude's mind. No self-rated confidence: it isn't calibrated. |
| **Provenance**                  | The decision log records "owner", "accepted recommendation" or "delegated" for each decision. A bare "yes" is recorded honestly, not argued with. |
| **Own reason for irreversible choices** | For ADR-worthy decisions, Claude asks once for your one-line reason.                                    |
| **Domain language**             | Vague terms get a canonical name, synonyms to avoid, and an immediate glossary entry. 2–3 edge-case scenarios test the model (from grill-with-docs). |
| **ADRs only when earned**       | Only if hard to reverse, surprising without context and a real trade-off (from grill-with-docs). Everything else stays in the decision log. |
| **Challenged recommendation**   | The architecture reviewer picks the accepted recommendation with the highest cost of being wrong and argues for the alternative. If none carries real risk, it says so instead of inventing dissent. |
| **One line per decision**       | The decision log holds the choice, the alternatives and why · cost if wrong · reversible, in one line. Reasoning that needs more is an ADR candidate. A changed decision replaces its row; git keeps the history. |
| **Testable criteria**           | Acceptance criteria get IDs (`AC-01`) and a planned kind of evidence (test, or a described manual check where tests don't fit, e.g. game editor scenarios). Each belongs to exactly one slice. |

### One design instead of PRD, RFC and ADR

Product teams often split decisions into three documents: a **PRD** (what and why), an **RFC** (how, open for comments) and an **ADR** (what was decided, permanent). sliceflow keeps that separation, but inside one file per feature, so a small feature doesn't turn into three documents:

| Classic document | In sliceflow | Lifecycle |
| ---------------- | ------- | --------- |
| PRD | **Part 1 — What and why**: problem with evidence, goals and non-goals, success signal, acceptance criteria. Asked without recommendations (your calls). For an epic of several features, a discovery or brief note in `paths.context` plays this role | frozen at Gate 1 |
| RFC | **Part 2 — How**: solution outline, decision log, slices. The "comments" come from the bounded grill and the fresh-context critics, not from a comment period | changes only through Gate 1 |
| ADR | Split off only when a decision is hard to reverse, surprising and a real trade-off. One decision, about a page, never rewritten: a changed decision gets a superseding ADR | immutable |
| — | **Part 3 — State**: current state (at most three lines), open questions, review notes | changes freely |

The design comes in two forms. **Compact** (standard tier, at most two slices, no UX step, no new ADR): about one page, without success signal, domain-rules table and UX section. **Full** (everything else, always for critical): under the size budget `design.budgetKB` (default 15 KB). A full design over budget is usually two features. The architecture reviewer checks form and size.

Why the limits: in practice designs grew to 40–70 KB, mostly from long decision rows and evidence tables of finished slices. Every build session and every reviewer read all of it. Slice reviewers now get `.sliceflow-review/design-excerpt.md` (the slice, its criteria and the decisions and rules that concern it, copied verbatim) and open the full design only when they need more.

### The UX step

Requirements say what a feature must do; they don't say how it feels to use. For every feature with a user interface, `/sliceflow:architect` runs a UX step **between the what/why and the how**, because UX choices often change the architecture and the criteria (autosave instead of a save button, undo instead of a confirmation, bulk actions, optimistic updates). After Gate 1 it would be too late: the slices are already cut.

| Element | How it works |
| ------- | ------------ |
| **Users and context first** | Who uses it, how often, on which device, with how much expertise: what/why questions, asked without a recommendation. Unknowns go to the customer as open questions. |
| **Consistency beats best practice** | Claude first looks up the app's existing screens, components and `ux.designSystem`; a break from them needs a clear gain and is named as such. |
| **Research on concrete problems** | Claude names 1–5 concrete interaction problems; `ux-expert` researches each (platform guidelines, WAI-ARIA, NN/g, Baymard, mature design systems) and returns options, a recommendation with counter-argument, accessibility needs and sources. No generic heuristics lists. Search queries stay generic: no customer or project names leave the machine. |
| **Flows, states, microcopy** | Mermaid user flows, a view × state table (empty, loading, error, large data, success), key texts using the glossary's terms. |
| **Patterns are decisions** | Each chosen pattern is a how-decision: recommendation, strongest counter-argument, source, cost if wrong; logged with "decided by". |
| **UX becomes criteria** | What must hold for users becomes `AC-xx` with evidence: e2e test, automated accessibility check plus keyboard/screen-reader check, or a described manual check. |
| **Pattern catalogue** | `ux.patterns` points to a short table of how the app solves recurring problems (lists of sent items, destructive actions, status display …), with the reference component and every place that uses it. A catalogued problem gets its pattern without a question; a new pattern becomes a row, and the places that solve the same problem differently are aligned in the feature or recorded as known deviations. Builds and the UX reviewer keep the rows current, so consistency survives across sessions without living in memory. |
| **Design reference** | `ux.designSystem` points to the app's look, ideally a short `DESIGN.md` (tokens, fonts, spacing, main components); `/sliceflow:init` offers to write one, or a tool such as Impeccable's `document` command can capture it. Mockups are drawn from it and `ux-expert` checks against it. Without one, `Explore` summarises the styles so stylesheets stay out of the design conversation. |
| **Visuals: wireframe or mockup** | When the UX step applies, Claude settles the level up front: `none`, `wireframe` (grey boxes and real text, for layout and step order; or frames on the Miro board) or `mockup` (in the app's real look, inside the screen it lives in, with a switcher through views and states). Default `ask`: Claude proposes a level with a reason and you decide. Say "with mockup" in the feature request, set it for the whole session ("mockups for this session") or for the project with `ux.visuals`. Either way one self-contained HTML file next to the design, made once flows and states stand, at most two iterations. A picture, not a prototype: to try it in the running app, the first slice becomes a UI shell with sample data. |
| **Design refresh on request** | To move the UI to a new visual style or layout (colour palette, typography, density, component look, page structure) instead of extending the current one, ask for a design refresh. Claude clarifies whether the refresh is a feature of its own, uses Anthropic's `frontend-design` skill for the visual direction if installed (not part of sliceflow; enable it per project with `"frontend-design@claude-plugins-official": true` under `enabledPlugins`, because it also fires on ordinary UI work), and presents 2–3 directions applied to the same view; you choose. The chosen direction updates `ux.designSystem` and is rolled out in its own tokens/theme slice. Without such a request, consistency with the current design remains the rule. |
| **Budget and critique** | `ux.rounds` (default 1), separate from the grill budget. `ux-expert` critiques the UX section with a fresh context, in parallel with the architecture reviewer, including a challenged recommendation. |
| **In review** | Slices marked "UI" get `ux-expert` in `/sliceflow:review-slice`, with screenshots of the changed views and states when the app can be run with a browser tool. |

**Wayfinder** (also by Matt Pocock) is not plan mode. It maps work that spans many sessions as issues in the issue tracker. Worth considering for multi-week epics with several people; overkill for a single feature.

## 6. Building blocks

| Block              | Question it answers                 | Where                                                                      |
| ------------------ | ----------------------------------- | -------------------------------------------------------------------------- |
| `CLAUDE.md`        | What always applies here?           | Project root. Conventions, commands, hard boundaries                       |
| Project profile    | What is project-specific for sliceflow?  | `.claude/sliceflow.json`: language, paths, checks, grill budget, review focus |
| Skills             | How do we do X, step by step?       | Plugin: `architect`, `build-slice`, `review-slice`, `init`                 |
| Subagents          | Who does a sub-task with a fresh context? | Plugin: three reviewers, `ux-expert`; built-in `Explore`             |
| Hooks              | What must happen every time?        | Plugin: format + lint after edits, typecheck before Claude finishes (quality, not security) |
| Permissions        | What may never happen without me?   | Project `.claude/settings.json`: secrets, generated files, gates 3–5 (plugins can't ship permissions) |
| Plan mode          | Read-only planning with an approval | Built in; Gate 2                                                           |
| MCP                | Which external systems?             | e.g. Miro for whiteboards, GitHub, issue trackers                          |
| CI                 | Independent check after the agent   | The project's pipeline                                                     |

**The skills are user-invoked only** (`disable-model-invocation: true`): each starts a multi-step process with gates, so you start it on purpose.
**The reviewers are read-only** (Read, Grep, Glob; no shell; `ux-expert` additionally has WebSearch and WebFetch for research): a reviewer that also fixes mixes two jobs and hides what it found. `/sliceflow:review-slice` runs the checks first and hands them a review package (`.sliceflow-review/`: diff, file list, check results and evidence, and an excerpt of the design for the slice). They get the design and the result, never the builder's reasoning, and treat the builder's evidence as a claim to verify.
**Models:** the architecture and security reviewers and `ux-expert` run on Opus with high effort (judgement), the code reviewer on Sonnet (volume).

## 7. Project profile (`.claude/sliceflow.json`)

All keys are optional. Without a profile, the skills use defaults and the hooks do nothing. File protection lives in permission rules, not here.

| Key                         | Used by             | Meaning                                                             |
| --------------------------- | ------------------- | ------------------------------------------------------------------- |
| `owner`                     | skills, reviewers   | How to address the decision maker                                   |
| `language.docs` / `.code`   | all                 | Language of docs, questions, commit and PR texts / of code          |
| `baseBranch`, `branchPattern` | build, review     | Branching                                                           |
| `ship.confirm`              | review, ship-guard hook | Gate 3: `pr-only` (commit, push, PR without asking; you review the PR; no commit or push on the base branch) or `each` (ask for each; default when missing) |
| `ship.secretScan`           | ship-guard hook     | Command run before `git push`/`gh pr create`; `{range}` = commits not on any remote. Template: gitleaks. Findings or a scanner that can't run block the push. Empty = no scan (`pr-only` then falls back to asking) |
| `paths.*`                   | all                 | `context`, `features`, `featureTemplate`, `decisions`, `glossary`, `rules`, `plan`, `prTemplate` |
| `grill.*`                   | architect, build    | Questions per round, rounds, rounds for critical, `highRiskTopics` (= what makes a change critical) |
| `design.budgetKB`           | architect, architecture reviewer | Size budget of a full-form design in KB (default 15) |
| `ux.*`                      | architect, review, ux-expert | `rounds` (UX step budget, default 1), `accessibility` (bar, default WCAG 2.2 AA), `designSystem` (path to component/design-system docs), `patterns` (path to the UX pattern catalogue), `uiPaths` (where UI code lives: triggers the UX review), `visuals` (`ask` · `none` · `wireframe` · `mockup`, default `ask`; a choice for the feature or session wins) |
| `checks.formatFile` / `lintFile` + `*Extensions` | PostToolUse hook | Per-file commands, `{file}` = edited file          |
| `checks.typecheck` + `typecheckExtensions` | Stop hook   | Runs when Claude edited matching files since the last check       |
| `checks.all`, `checks.extra`| build, review       | Full local gate; slower extras (e.g. SAST in Docker)                |
| `humanReviewAreas`          | security reviewer, PR | Areas that always need a human reviewer                           |
| `review.*`                  | review, reviewers   | Security standard, security triggers, architecture triggers (paths that make a standard slice structural, so it gets the architecture reviewer), `generatedPaths` (globs left out of the reviewers' diff, e.g. migration snapshots), extra checklist items |

**Generic vs. project-specific:** the plugin holds the process; the profile and `CLAUDE.md` hold the project's facts. If you find yourself wanting a different skill text for one project, first try a profile key or a line in `CLAUDE.md`.

## 8. A feature end to end

1. **Design.** `/sliceflow:architect Monthly membership fees with invoice export` → 5-line context summary, proposed tier and form (compact/full), UX step yes/no → grill what/why → UX step (users and context, `ux-expert` research, flows and states, UX criteria, wireframes if useful) → grill how → options and decision log → feature design with criteria, slices and tiers → critiques (architecture, UX) → **Gate 1** (impossible while a blocking question is open). Bring the whiteboard: paste a photo, or let Claude read the Miro board via MCP.
2. **Build.** `/clear`, then `/sliceflow:build-slice docs/features/membership-fees.md#A` → plan in plan mode, one proof per criterion → **Gate 2** → branch → failing test, implementation, green, per criterion. Hooks format and lint every edit; the typecheck runs when Claude finishes a turn in which it edited code. Ends with an evidence table and, if green, continues with the review in the same session.
3. **Review.** Continues from the build (or `/sliceflow:review-slice` on its own) → checks → review package with design excerpt → reviewers by tier (architecture only for structural standard slices), in parallel → triage (fix / reject with reason / ask, asked together at the end) → checks again → evidence of the final state, commit message, PR text → secret scan → PR opened for your review (**Gate 3**; with `each`, Claude asks first).
4. **Ship.** CI, then you merge (**Gate 4**) and deploy (**Gate 5**).
5. **Retro** every few slices: repeated mistake → line in `CLAUDE.md` or the profile; reviewer noise or blind spot → `review.*` or the agent file; rule that must never break → hook or permission; harmless prompts → allow rules (`/fewer-permission-prompts`).

The process also learns from outside: the **radar** (`radar/README.md`) is a weekly cloud routine that scans official sources first (blogs only as signals) for developments that would change sliceflow, writes a report of at most five items, logs every item it evaluated and opens a PR from a `radar/` branch. It never edits the plugin. A GitHub workflow sends a Telegram message when that PR opens. You decide what to adopt; adopted changes go through the normal flow.

## 9. New project in five steps

1. Install once per machine: `/plugin marketplace add caipiridev/sliceflow-agentic-workflow` and `/plugin install sliceflow@caipiridev-plugins`.
2. In the project: `/init` (Claude Code's own) if there is no `CLAUDE.md`, then `/sliceflow:init`.
3. Review the generated profile and permissions; add deny rules for anything irreversible in this project.
4. Restart the session and test once: read and edit `.env`, introduce a lint error and a type error, try `gh pr merge`, and with `pr-only` a commit on the base branch. Each must be blocked or prompt. For the plugin itself: `tests/guarantees.sh` (hooks, free) and `tests/guarantees.sh --live` (permission template, a few small model calls). To prove this project's rules with real runs: `SLICEFLOW_SETTINGS=<project>/.claude/settings.json plugins/sliceflow/tests/guarantees.sh --live` from the plugin repo.
5. First feature through all three skills, then a short retro.

After a plugin update, run `/sliceflow:init` again in each project: it proposes only what the project is missing (profile keys, permission rules, `CLAUDE.md` lines), on a branch of its own.

## 10. Optional extensions

| Extension                          | When it pays off                                                                 |
| ---------------------------------- | -------------------------------------------------------------------------------- |
| Second model review (Codex, Gemini CLI) | High-risk slices; a different model has different blind spots              |
| Matt Pocock's skills (`grill-me`, `wayfinder`) | Non-code grilling; multi-session epics tracked as issues            |
| Claude Code GitHub Action          | Reviews or fixes triggered from PR comments                                      |
| Dynamic workflows (`.claude/workflows/*.js`) | Large fan-outs, e.g. auditing every module in parallel                 |
| Worktrees (`isolation: worktree`, `claude -w`) | Parallel slices or agents without file conflicts                     |
| Branch protection / required checks | As soon as code runs in production; makes Gate 4 technical. Needs GitHub Pro for private repos |
| Bash sandbox (`/sandbox`, `sandbox.filesystem.denyRead`) | Real secrets on disk: closes the `grep -r` gap (tested). Restricts network by default, so allow the hosts the project needs |
| Plugin evals (`claude plugin eval`) | After 3–5 real slices: a few cases for tier routing, blocking questions, missing evidence, resume. Each case runs 3× with and 3× without the plugin, so keep it small |
| Metrics | Start with one retro line per slice (human time, rework, escaped defects). Build nothing bigger until the data asks for it |

## 11. Changelog

- **0.3.11 (2026-12-22):** From a project retro. **For your review:** every PR opens with at most five hotspots (link, what the code does, a yes/no question), taken from the security reviewer's new "Hotspots for the owner" section, so the owner can review a large PR in minutes. **UX pattern catalogue** (`ux.patterns`, template `templates/ux-patterns.md`): the architect reuses catalogued patterns, records new ones with the places that deviate, builds keep the rows current, `ux-expert` flags silent deviations. `review.generatedPaths` keeps generated files out of the reviewers' diff. Gate 1 asks once for the owner's own reason on costly accepted recommendations in critical features. The slice PR writes the design state as it reads after the merge, so no follow-up commit is needed.
- **0.3.10 (2026-12-13):** `/sliceflow:init` also upgrades. Run in a project that already has a profile, it compares profile, permission rules and `CLAUDE.md` with the current templates and proposes only the gaps, on a branch of its own. Main case: projects set up before 0.3.8 still have `ask` rules on `git push` and `gh pr create`, which win over auto mode, so every push and PR prompts; init offers the switch to `pr-only` and also finds `CLAUDE.md` rules such as "commit only after the owner's OK" that would keep Claude asking. After an update: `/sliceflow:init` in each project.
- **0.3.9 (2026-12-11):** Fewer interruptions in a slice. `/sliceflow:build-slice` asks all questions the slice needs in one round with the plan (Gate 2) and then works through: implementation details it decides itself and records in `.sliceflow-review/decisions.md` (PR section "Decisions made by Claude", also in the PR template); manual checks become owner to-dos in the PR instead of a stop. A green build continues directly with the review in the same session, without waiting for `/sliceflow:review-slice`. Review findings marked "ask owner" are asked together at Gate 3 instead of one by one; with `pr-only`, a `pending` manual check no longer holds back the PR. Build no longer asks about committing (that is Gate 3). Background: timing data from real sessions showed long waits on questions asked in the middle of a run.
- **0.3.8 (2026-12-11):** Gate 3 without three prompts. New profile block `ship`: with `confirm: "pr-only"` (the new template default) Claude commits, pushes and opens the PR at the end of `/sliceflow:review-slice` and you review the PR; it still asks when a criterion isn't `passed`, a triage item waits for you or no secret scan is set. New PreToolUse hook `ship-guard`: before `git push` and `gh pr create` it runs `ship.secretScan` (template: gitleaks) over the commits not yet on any remote and blocks on findings or when the scanner can't run; with `pr-only` it also blocks commit and push on the base branch, which closes the bare-`git push`-on-`main` gap. `confirm: "each"` (and a missing key) keeps the old behaviour. The security reviewer now also looks for real personal data in fixtures and tests. **Existing projects** keep asking until you switch: install gitleaks, add `"ship": {"confirm": "pr-only", "secretScan": "gitleaks git --no-banner --no-color --redact -v --log-opts='{range}' ."}` to `.claude/sliceflow.json`, move `Bash(git commit *)`, `Bash(git push *)`, `Bash(gh pr create *)` from `ask` to `allow` in `.claude/settings.json`, update the Gate 3 line in `CLAUDE.md` from `templates/CLAUDE-workflow.md`, and restart the session.
- **0.3.7 (2026-12-11):** Faster in existing projects: the typecheck hook runs only when Claude edited matching files (`Edit`/`Write`) since the last check in this session. Before, it ran after every turn as soon as any matching file was uncommitted, so the owner's own work in progress triggered a full typecheck after each answer, even during the architect interview. The record of edited files lives in `.git/sliceflow/` and is cleared after two days. Changes made only through shell commands are still caught by `checks.all` at the end of the build and in the review.
- **0.3.6 (2026-12-11):** One-page overview hosted at **sliceflow.caipiri.dev** (GitHub Pages, built from `docs/site/index.html`), with a new big-picture diagram: people decide in the top lane, Claude Code works in the lane below, with skills, hooks and subagents marked at each step.
- **0.3.5 (2026-12-10):** The repo moved to the GitHub organisation `caipiridev`: install with `claude plugin marketplace add caipiridev/sliceflow-agentic-workflow`. Old links redirect; marketplace and plugin names are unchanged.
- **0.3.4 (2026-12-10):** The plugin moved to `plugins/sliceflow/` with its own README (commands, examples, what it does in your project) and icon, ready for the plugin directory; guide, web version and radar stay in the repo outside the plugin. Install commands are unchanged.
- **0.3.3 (2026-12-10):** `frontend-design` stays optional and per project: `/sliceflow:init` offers it for UIs whose style isn't settled, and a design refresh without it names how to enable it.
- **0.3.2 (2026-12-10):** Mockups are drawn from `ux.designSystem` (ideally a `DESIGN.md`, offered by `/sliceflow:init`) or from a style summary by `Explore`. **Design refresh on request:** directions via the `frontend-design` skill if installed, the owner chooses, the result updates the design system in a slice of its own.
- **0.3.1 (2026-12-09):** UX visuals: besides low-fi wireframes, a **mockup in the app's look** (real styles, inside its screen, states clickable). The architect settles the level in step 1: `ux.visuals` (default `ask`: Claude proposes, the owner decides), overridable per feature or for the session. `ux-expert` checks the mockup against the app in critique and the screenshots against it in slice review.
- **0.3.0 (2026-12-09):** Renamed from `flow` to **sliceflow** (marketplace `caipiridev-plugins`), because several public plugins are called `flow` and plugins with the same name share a command namespace: skills are `/sliceflow:…`, agents `sliceflow:…`, the profile `.claude/sliceflow.json` (hooks still read `.claude/flow.json` as a fallback), the review package `.sliceflow-review/`. Lean design documents. The feature design is split into Part 1 what and why (PRD core: problem, goals and non-goals, success signal, criteria; frozen at Gate 1), Part 2 how, Part 3 state; compact form for small standard features, size budget `design.budgetKB` for full ones, one line per decision, evidence tables only in the PR, current state at most three lines, ADRs about one page. Slice reviewers read `.sliceflow-review/design-excerpt.md` instead of the whole design; for standard slices the architecture reviewer runs only when the slice is structural (`review.architectureTriggers`, new module, contracts, migrations, dependencies, deviation from the design). Upgrade notes for existing projects: `docs/upgrade-0.3.md`. Also in this release: UX step in `/sliceflow:architect` between what/why and how, with the new `ux-expert` subagent (web research, design critique, UI slice review), UX section in the feature template, optional low-fi wireframes, profile block `ux.*`. Live permission tests against a project's own settings (`SLICEFLOW_SETTINGS`), with checks for `pnpm-lock.yaml`, `*.tfvars` and deploy/infra commands. Radar: Telegram message when the weekly radar opens its PR (`.github/workflows/radar-notify.yml`).
- **0.2 (2026-12-03):** after an external review (`docs/reviews/2026-12-03-chatgpt-review.md`). Tiers light / standard / critical. Acceptance criteria with IDs and evidence; "done means proven". Slice state and resume in the design. Open questions typed blocking / deferred / delegated; self-rated confidence replaced by assumptions, cost of being wrong and reversibility. Reviewers without shell, fed a review package. File protection via permission rules instead of a hook; push and merge bypasses closed; protection matrix with tests (`tests/guarantees.sh`). Typecheck hook blocks only for errors in changed files. Evals and metrics deferred until real usage.
- **0.1 (2026-12-03):** first version, extracted from a real client project. Bounded grill with provenance and challenged recommendation; profile-driven hooks.
