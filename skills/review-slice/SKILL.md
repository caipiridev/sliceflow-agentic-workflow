---
name: review-slice
description: Review the current slice branch with independent read-only reviewer subagents in parallel, triage and fix findings, re-run the local gate, then prepare commit message and PR description for the owner (Gate 3).
argument-hint: "[base branch]"
disable-model-invocation: true
---

# Review a slice

Base: `$ARGUMENTS` (empty = `baseBranch` from `.claude/flow.json`, else `main`) · branch: !`git branch --show-current`

Read `CLAUDE.md` and `.claude/flow.json` (`checks.all`, `checks.extra`, `review.*`, `humanReviewAreas`, `paths.prTemplate`, `language.*`). This session may be the one that built the slice: fixing review findings here is fine, the reviewers bring the fresh view.

## 1. Gate first

Run `checks.all`. If something is red, fix it before any reviewer sees the slice: reviewing a broken slice wastes their context.

## 2. Review package

Write the package the reviewers read (they have no shell):

```
mkdir -p .flow-review
git diff <base>...HEAD > .flow-review/diff.patch      # plus uncommitted changes if any: git diff HEAD >> …
git diff --name-only <base>...HEAD > .flow-review/files.txt
```

and `.flow-review/checks.txt`: each command of `checks.all` with its result (passed / failed / not run, and why), and the evidence table of the slice's acceptance criteria (from `/flow:build-slice`, refreshed if anything changed since). Write only what actually ran on the current state; never "passed" for something that did not run.

If the slice changes the UI (column "UI" in the design, or the diff touches `ux.uiPaths`) and the project can run locally with a browser tool available (e.g. Chrome DevTools MCP, the `run` skill), save screenshots of the changed views in the states the design names (empty, error, success …) to `.flow-review/screenshots/<view>-<state>.png`. If that isn't possible, say so in `checks.txt`; don't fake it.

If `.flow-review/` is not in `.gitignore`, add it.

## 3. Parallel review, fresh context

Pick reviewers by the slice's tier (from the design; light changes have none). In **one message, in parallel**, launch:

- `flow:code-reviewer` — correctness and tests — **always**
- `flow:architecture-reviewer` — decisions, boundaries, rules, simplicity — **standard and critical**
- `flow:security-reviewer` — **critical**, and in any tier when the diff touches `humanReviewAreas` or `review.securityTriggers`
- `flow:ux-expert` in **slice** mode — **standard and critical** slices that change the UI (see step 2)

If the diff turns out riskier than its tier (e.g. a light fix that touches auth), use the higher tier's reviewers and tell the owner. For **critical** slices, offer a second-model review (another vendor's CLI on the same review package) before Gate 3; it's the owner's choice.

Give each: the base branch, the feature design path, the slice and its criterion IDs, and "the review package is in `.flow-review/`". Don't pass your own assessment or the build history: they should judge the result, not your reasoning. In the design, set the slice to `in review`.

## 4. Triage

One table: finding · reviewer · severity · decision (**fix** / **reject** with reason / **ask owner**). Fix the "fix" items. Never drop a finding silently: rejected ones go into the PR's known risks or to the owner.

## 5. Gate again

After fixes, run `checks.all` again, then `checks.extra` (slower checks such as SAST in Docker; ask before the first run in a session if they are not pre-approved), and refresh the evidence table. Results must match the final state of the branch.

## 6. Gate 3 — prepare for the owner

Show, in `language.docs`:

1. summary of the change and the triage table,
2. check results and the **evidence table** of the final state. If a criterion is not `passed`, say so first: the slice is not done, and the owner decides whether it ships anyway (record that decision in the design),
3. the proposed commit message (project conventions, no AI attribution unless the project wants it),
4. the PR description from `paths.prTemplate` (if any), with the human-review checkboxes ticked from the security reviewer's list and the evidence table as its own section (add the section if the template has none).

Ask: **commit, push and open the PR?** Each of these needs the owner's OK; the permission settings ask as well. Before adding commits to a branch with an existing PR, check it isn't merged yet (`gh pr view`). Never merge. After the PR is opened, update the design's "Current state" (PR link, next action: owner merges) and delete `.flow-review/`. The slice becomes `merged` when a later session or the owner sees the PR merged.
