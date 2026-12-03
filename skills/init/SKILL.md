---
name: init
description: Set up the flow workflow in the current project — project profile (.claude/flow.json), permission settings, CLAUDE.md workflow section, docs skeleton — adapted to the project's stack and language. Run once per project.
disable-model-invocation: true
---

# Set up flow in this project

Templates: `${CLAUDE_SKILL_DIR}/../../templates/`

1. **Inspect** the repo: language/stack, package manager, existing check commands (scripts in package.json, Makefile, pyproject…), existing docs (ADRs, glossary, plan, PR template), CLAUDE.md, `.claude/settings.json`, the language the docs are written in.
2. **Ask** the owner in one round (`AskUserQuestion`, max 4 questions): how to address the owner, docs language (default English), anything the project must never let the agent do (cloud, deploy, data), the security standard if not ASVS L2.
3. **Propose** the files below as a diff summary, then write them after the owner's OK. Never overwrite existing content: merge.
   - `.claude/flow.json` from `templates/flow.json`, with the real check commands (prefer the project's scripts), real doc paths (reuse existing folders, don't create parallel ones), protected files (secrets, lockfiles, generated files).
   - `.claude/settings.json`: merge `templates/settings.json` (permissions, `enabledPlugins`), add allow rules for the check commands, deny rules for the project's irreversible commands. If the project forbids AI attribution, add `"attribution": {"commit": "", "pr": ""}`.
   - `CLAUDE.md`: add the section from `templates/CLAUDE-workflow.md` (translated to the docs language), or run `/init` first if there is no CLAUDE.md.
   - Only what is missing: `docs/features/`, `docs/decisions/` with `templates/adr-template.md`, the glossary file, `.github/pull_request_template.md`.
   - `.gitignore`: `.claude/settings.local.json`.
4. **Verify the guarantees** and report each result:
   - a hook test: pipe a fake Edit of `.env` into `${CLAUDE_SKILL_DIR}/../../hooks/protect-files.sh` with `CLAUDE_PROJECT_DIR` set; expect exit 2,
   - each command in `checks.all` runs,
   - `jq . .claude/flow.json` parses.
5. Tell the owner to restart the session so settings load, and that the first feature starts with `/flow:architect`.
