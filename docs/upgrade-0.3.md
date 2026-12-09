# Upgrading a project to multipitch 0.3 (formerly flow)

For Claude in a project that already uses the plugin under its old name `flow`, when the owner asks to adopt 0.3. Two changes: the plugin is now called **multipitch** (marketplace `caipiridev-plugins`), and the design documents get leaner. What changed and why: guide, changelog 0.3.0 and section "One design instead of PRD, RFC and ADR". Write everything in the project's `language.docs`, keep its terms (ID prefix, marker labels, owner name), and follow its commit rules: own branch (e.g. `chore/multipitch-0.3`), nothing committed without the owner's OK.

Start by showing the owner a short plan (steps 0–5 with the files you will touch), then work through it.

## 0. New plugin name

The skills and agents come from the plugin. If `jq '.plugins | keys' ~/.claude/plugins/installed_plugins.json` still lists `flow@agentic-workflow` and no `multipitch@caipiridev-plugins`, ask the owner to run (you can't: these change the owner's setup), from the project folder:

```sh
claude plugin uninstall flow@agentic-workflow -s project      # only if it was installed for this project
claude plugin uninstall flow@agentic-workflow
claude plugin marketplace remove agentic-workflow
claude plugin marketplace add <path or GitHub repo of the plugin>
claude plugin install multipitch@caipiridev-plugins
claude plugin install multipitch@caipiridev-plugins -s project  # if it was installed for this project before
```

and restart the session. Then, in the project:

- `git mv .claude/flow.json .claude/multipitch.json` (the hooks fall back to the old name until then; skills and reviewers don't).
- `.claude/settings.json`: `enabledPlugins` key `flow@agentic-workflow` → `multipitch@caipiridev-plugins` (the install may already have done it; don't leave both).
- `.gitignore`: `.flow-review/` → `.multipitch-review/`.
- Every mention of `/flow:…` commands, `flow:…` agents, `.claude/flow.json` and `.flow-review/` in CLAUDE.md, the workflow docs and the feature template. Leave history alone (merged designs, ADRs, discovery notes, changelogs).

## 1. Feature template

If `paths.featureTemplate` points to a project template, rebuild it from the plugin's `skills/architect/feature-template.md`, translated, and keep every project-specific adaptation (criterion prefix such as `AK-`, marker labels, project columns, contract paths). Mapping from the old sections:

| Old | New |
| --- | --- |
| Problem and goal | Part 1: Problem + Goals and non-goals |
| Out of scope | Non-goals |
| — | Success signal _(full)_ |
| Acceptance criteria, Domain rules, UX | Part 1, unchanged (rules and UX marked _(full)_) |
| Solution outline, Decision log, Slices | Part 2; decision log with one line per row, slices with a PR column |
| Current state, Open questions, Review | Part 3; current state at most three lines, review one line per reviewer |

Keep the header line about the compact form, the size budget and the lifecycle (Part 1 frozen at approval).

## 2. Profile (`.claude/multipitch.json`)

- `design.budgetKB`: 15 unless the owner wants another number.
- `review.architectureTriggers`: paths that make a standard slice structural, so it gets the architecture reviewer. Derive them from the project's architecture (CLAUDE.md, ADRs): module entry points, the shared contracts package, the migrations folder, dependency manifests, infrastructure. Propose the list to the owner; don't guess silently.

Check with `jq . .claude/multipitch.json`.

## 3. Project workflow docs

Update the project's description of the workflow (CLAUDE.md workflow section, a workflow README if there is one): compact/full form, evidence in the PR instead of the design, architecture reviewer only for structural standard slices, design excerpt in the review package.

## 4. Existing feature designs

Only designs with slices still to build matter: every build session and reviewer reads them. Leave finished designs (all slices merged) and accepted ADRs as they are: ADRs are immutable, and finished designs are no longer read in the loop.

For each active design:

1. **Evidence out of the design.** For each merged slice, check that its PR description holds the evidence table (`gh pr view <n> --json body`). Then replace the evidence section in the design with the PR column in the slice table. If a PR lacks its evidence, don't edit the PR yourself: list it for the owner. Git keeps the removed text; name the commit that still has it in your report.
2. **Current state** down to at most three lines.
3. **Decision log** to one line per row where the meaning stays identical: chosen option (alternatives), decided by, why · cost if wrong · reversible. Never change a decision, a criterion or a slice: then no new Gate 1 is needed. A reason you can't shorten without losing a fact stays, and goes on your list as an ADR candidate for the owner.
4. **Review section** to one line per reviewer.
5. Don't restructure an approved design into Parts 1–3; new designs use the new template.

Measure before and after (`wc -c`) and say whether the design is now under `design.budgetKB`. If it is still far over, say so: the split into features is the owner's call, not a cleanup.

## 5. Report and hand over

Show: files changed, sizes before/after, PRs without evidence, ADR candidates, the proposed `architectureTriggers`, and the commit message. Wait for the owner's OK before committing, per the project's rules.
