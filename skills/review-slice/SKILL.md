---
name: review-slice
description: Review the current slice branch with independent read-only reviewer subagents in parallel, triage and fix findings, run the full local gate, then prepare commit message and PR description for the owner (Gate 3).
argument-hint: "[base branch]"
disable-model-invocation: true
---

# Review a slice

Base: `$ARGUMENTS` (empty = `baseBranch` from `.claude/flow.json`, else `main`) · branch: !`git branch --show-current`

Read `CLAUDE.md` and `.claude/flow.json` (`checks.all`, `checks.extra`, `review.*`, `humanReviewAreas`, `paths.prTemplate`, `language.*`).

## 1. Parallel review, fresh context

In **one message, in parallel**, launch:

- `flow:code-reviewer` — correctness and tests
- `flow:architecture-reviewer` — decisions, boundaries, rules, simplicity (pass the feature design path)
- `flow:security-reviewer` — **only if** the diff touches any of `humanReviewAreas` or `review.securityTriggers`

Give each the base branch and the design path. They are read-only and don't see this conversation.

## 2. Triage

One table: finding · reviewer · severity · decision (**fix** / **reject** with reason / **ask owner**). Fix the "fix" items and re-run affected tests. Never drop a finding silently: rejected ones go into the PR's known risks or to the owner.

## 3. Gate

Run `checks.all`, then `checks.extra` (slower checks such as SAST in Docker; ask before the first run in a session if they are not pre-approved).

## 4. Gate 3 — prepare for the owner

Show, in `language.docs`:

1. summary of the change and the triage table,
2. check results,
3. the proposed commit message (project conventions, no AI attribution unless the project wants it),
4. the PR description from `paths.prTemplate` (if any), with the human-review checkboxes ticked from the security reviewer's list.

Ask: **commit, push and open the PR?** Each of these needs the owner's OK; the permission settings ask as well. Before adding commits to a branch with an existing PR, check it isn't merged yet (`gh pr view`). Never merge.
