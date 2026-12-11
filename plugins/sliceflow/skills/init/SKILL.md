---
name: init
description: Set up the sliceflow workflow in the current project — project profile (.claude/sliceflow.json), permission settings, CLAUDE.md workflow section, docs skeleton — adapted to the project's stack and language. Run once per project.
disable-model-invocation: true
---

# Set up sliceflow in this project

Templates: `${CLAUDE_SKILL_DIR}/../../templates/`

1. **Inspect** the repo: language/stack, package manager, existing check commands (scripts in package.json, Makefile, pyproject…), existing docs (ADRs, glossary, plan, PR template), CLAUDE.md, `.claude/settings.json`, the language the docs are written in.
2. **Ask** the owner in one round (`AskUserQuestion`, max 4 questions): how to address the owner, docs language (default English), anything the project must never let the agent do (cloud, deploy, data), the security standard if not ASVS L2.
3. **Propose** the files below as a diff summary, then write them after the owner's OK. Never overwrite existing content: merge.
   - `.claude/sliceflow.json` from `templates/sliceflow.json`, with the real check commands (prefer the project's scripts), real doc paths (reuse existing folders, don't create parallel ones). `ux.uiPaths` from the project's real UI folders and `ux.designSystem` from an existing design system or component docs; if there is none, offer to write a short `DESIGN.md` from the real styles (colour and spacing tokens, fonts, radii, the main components and where they live) and point the key to it, else leave it empty; keep `ux.visuals` at `ask` unless the owner names a default; drop the `ux` block if the project has no user interface.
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
