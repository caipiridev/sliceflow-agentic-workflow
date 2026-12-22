---
name: init
description: Set up the sliceflow workflow in the current project — project profile (.claude/sliceflow.json), permission settings, CLAUDE.md workflow section, docs skeleton — adapted to the project's stack and language. Run once per project; run it again after a plugin update to bring an existing project up to date.
disable-model-invocation: true
---

# Set up sliceflow in this project

Templates: `${CLAUDE_SKILL_DIR}/../../templates/`

If `.claude/sliceflow.json` (or the old `.claude/flow.json`) already exists, skip to **Upgrade an existing project** below.

1. **Inspect** the repo: language/stack, package manager, existing check commands (scripts in package.json, Makefile, pyproject…), existing docs (ADRs, glossary, plan, PR template), CLAUDE.md, `.claude/settings.json`, the language the docs are written in.
2. **Ask** the owner in one round (`AskUserQuestion`, max 4 questions): how to address the owner, docs language (default English), anything the project must never let the agent do (cloud, deploy, data), the security standard if not ASVS L2.
3. **Propose** the files below as a diff summary, then write them after the owner's OK. Never overwrite existing content: merge.
   - `.claude/sliceflow.json` from `templates/sliceflow.json`, with the real check commands (prefer the project's scripts), real doc paths (reuse existing folders, don't create parallel ones). `ux.uiPaths` from the project's real UI folders and `ux.designSystem` from an existing design system or component docs; if there is none, offer to write a short `DESIGN.md` from the real styles (colour and spacing tokens, fonts, radii, the main components and where they live) and point the key to it, else leave it empty; for a project with a user interface, offer a pattern catalogue from `templates/ux-patterns.md` next to the design docs (seeded with the recurring solutions you can see in the UI code, each with its reference component) and point `ux.patterns` to it; keep `ux.visuals` at `ask` unless the owner names a default; drop the `ux` block if the project has no user interface.
   - Gate 3 in the profile's `ship` block: propose `confirm: "pr-only"` (Claude commits, pushes and opens the PR; the owner reviews the PR) with `secretScan` from the template, which needs [gitleaks](https://github.com/gitleaks/gitleaks) (`gitleaks version`; if missing, ask the owner to install it, e.g. `brew install gitleaks`). Without a working scanner, or if the owner wants to confirm each step, use `confirm: "each"`. Say in one line why the scan matters: a pushed secret can't be taken back, closing the PR doesn't remove it.
   - `.claude/settings.json`: merge `templates/settings.json` (permissions; with `confirm: "each"` move `git commit *`, `git push *` and `gh pr create *` from `allow` to `ask`; `enabledPlugins`; if the project has a user interface whose visual style isn't settled yet, offer to add `"frontend-design@claude-plugins-official": true` so design refreshes in `/sliceflow:architect` can use Anthropic's `frontend-design` skill. Only on the owner's yes: the skill also fires on ordinary UI work and pulls it towards its own look), add allow rules for the check commands; `Read` **and** `Edit` deny rules for every secret file (a `Read` deny alone doesn't stop `echo > .env`); `Edit` deny rules for lockfiles and generated files; deny rules for the project's deploy and infrastructure commands. If the project forbids AI attribution, add `"attribution": {"commit": "", "pr": ""}`.
   - `CLAUDE.md`: add the section from `templates/CLAUDE-workflow.md` (translated to the docs language), or run `/init` first if there is no CLAUDE.md.
   - Only what is missing: `docs/features/`, `docs/decisions/` with `templates/adr-template.md`, the glossary file, `.github/pull_request_template.md`.
   - `.gitignore`: `.claude/settings.local.json` and `.sliceflow-review/`.
4. **Verify the guarantees** and report each result:
   - `${CLAUDE_SKILL_DIR}/../../tests/guarantees.sh` (hook tests) passes,
   - in this project, ask the owner to try once in a session: reading and editing `.env` are refused, `gh pr merge` is refused, with `each` `git commit` prompts, with `pr-only` `git commit` on the base branch is refused by the ship guard,
   - name the residual risks from the guide's "What is actually enforced" table that apply here (e.g. no branch protection yet),
   - each command in `checks.all` runs,
   - `jq . .claude/sliceflow.json` parses.
5. Tell the owner to restart the session so settings load, and that the first feature starts with `/sliceflow:architect`.

## Upgrade an existing project

The project was set up with an older version. Bring it to the current templates without touching what the owner chose. Write in the project's `language.docs`, keep its terms (owner name, ID prefixes, labels).

1. **Compare** each project file with its template and list only the gaps:
   - `.claude/sliceflow.json` vs `templates/sliceflow.json`: blocks and keys that are missing (e.g. `ship`, `ux`, `design`). Existing values stay.
   - `.claude/settings.json` vs `templates/settings.json`: missing `allow`, `ask` and `deny` rules. Gate 3 is the usual gap: if the profile has no `ship` block and `git commit *`, `git push *` or `gh pr create *` sit in `ask` (or are missing), the project predates 0.3.8 and every push and PR prompts, even in auto mode, because an explicit `ask` rule wins over auto mode.
   - `CLAUDE.md` vs `templates/CLAUDE-workflow.md`: workflow lines that are missing or outdated, and project rules that contradict the current setup, e.g. "commit or push only after the owner's OK, each time" while moving to `pr-only` (Claude follows the instruction and keeps asking). Also the project's workflow doc, if it describes Gate 3 or which commands ask.
   - Old plugin name `flow` (`.claude/flow.json`, `flow@agentic-workflow`): the plugin has to be reinstalled first; point the owner to `docs/upgrade-0.3.md` in the sliceflow repository and stop here.
2. **Ask** in one round (`AskUserQuestion`) only what the gaps need. For Gate 3: `pr-only` (recommended; needs gitleaks, check with `gitleaks version`) or keep asking for each step (`each`). Say in one line what `pr-only` changes: Claude commits, pushes and opens the PR; the owner reviews the PR; the ship guard scans unpushed commits for secrets and blocks commit and push on the base branch.
3. **Propose** the changes as a short diff summary per file and write them after the owner's OK, on a branch of its own (e.g. `chore/sliceflow-upgrade`), never on the base branch or mixed into an open slice branch; if the owner's working copy is busy, use a separate worktree. Never remove the owner's own rules; moving Gate 3 rules from `ask` to `allow` is part of the proposal, not a silent change. With `each`, Gate 3 rules stay in `ask` and the profile gets `"ship": {"confirm": "each"}`.
4. **Verify** as in step 4 above where it applies: `jq . .claude/sliceflow.json` parses; with `pr-only` the ship guard blocks `git commit` on the base branch and lets a push from a slice branch through (feed it a PreToolUse JSON in a scratch checkout, or ask the owner to try once).
5. Commit and open the PR per the project's rules (with `each`: only after the owner's OK). Tell the owner the change takes effect once the PR is merged, the base branch is merged into their working branch and the session is restarted.

