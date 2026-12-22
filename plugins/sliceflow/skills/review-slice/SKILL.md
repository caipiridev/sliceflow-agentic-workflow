---
name: review-slice
description: Review the current slice branch with independent read-only reviewer subagents in parallel, triage and fix findings, re-run the local gate, then commit, push and open the PR for the owner's review, or ask first, per ship.confirm (Gate 3).
argument-hint: "[base branch]"
disable-model-invocation: true
---

# Review a slice

Base: `$ARGUMENTS` (empty = `baseBranch` from `.claude/sliceflow.json`, else `main`) · branch: !`git branch --show-current`

Read `CLAUDE.md` and `.claude/sliceflow.json` (`checks.all`, `checks.extra`, `review.*`, `humanReviewAreas`, `paths.prTemplate`, `language.*`, `ship.*`). This session may be the one that built the slice (`/sliceflow:build-slice` continues here on its own when the build is green): fixing review findings here is fine, the reviewers bring the fresh view.

## 1. Gate first

Run `checks.all`. If something is red, fix it before any reviewer sees the slice: reviewing a broken slice wastes their context.

## 2. Review package

Write the package the reviewers read (they have no shell):

```
mkdir -p .sliceflow-review
git diff <base>...HEAD -- . <excludes> > .sliceflow-review/diff.patch      # plus uncommitted changes if any: git diff HEAD -- . <excludes> >> …
git diff --name-only <base>...HEAD > .sliceflow-review/files.txt
```

`<excludes>` is one `':(exclude)<glob>'` per entry of `review.generatedPaths` (generated files such as migration snapshots or lockfiles; none if the key is empty). They stay listed in `files.txt`; reviewers don't read thousands of generated lines.

and `.sliceflow-review/checks.txt`: each command of `checks.all` with its result (passed / failed / not run, and why), and the evidence table of the slice's acceptance criteria (from `.sliceflow-review/evidence.md` written by `/sliceflow:build-slice`, refreshed if anything changed since). Write only what actually ran on the current state; never "passed" for something that did not run.

And `.sliceflow-review/design-excerpt.md`, so reviewers don't each read the whole design: the design's path, title, tier and status; Part 1's problem and goals/non-goals; **verbatim**: the slice's row, its acceptance criteria, every decision-log row and domain rule that concerns this slice, open questions that name it, and the UX section's rows for its views and its visuals link (if the slice is UI), and the rows of the pattern catalogue (`ux.patterns`) the slice uses, adds or changes; then links to the ADRs, rules and glossary entries it touches. Copy, don't paraphrase: the excerpt must not carry your reading of the design. For a light change, the excerpt holds the change description and the criteria from the plan.

If the slice changes the UI (column "UI" in the design, or the diff touches `ux.uiPaths`) and the project can run locally with a browser tool available (e.g. Chrome DevTools MCP, the `run` skill), save screenshots of the changed views in the states the design names (empty, error, success …) to `.sliceflow-review/screenshots/<view>-<state>.png`. If that isn't possible, say so in `checks.txt`; don't fake it.

If `.sliceflow-review/` is not in `.gitignore`, add it.

## 3. Parallel review, fresh context

Pick reviewers by the slice's tier (from the design; light changes have none). In **one message, in parallel**, launch:

- `sliceflow:code-reviewer` — correctness and tests — **always**
- `sliceflow:architecture-reviewer` — decisions, boundaries, rules, simplicity — **critical** always; **standard** when the slice is structural: the diff touches `review.architectureTriggers`, adds a module or top-level folder, changes contracts or public interfaces, adds a migration, changes dependency manifests, or the build deviated from the design (a delegated decision logged during the build, an ADR touched). Otherwise skip it and say so in one line with the reason; the owner can still ask for it
- `sliceflow:security-reviewer` — **critical**, and in any tier when the diff touches `humanReviewAreas` or `review.securityTriggers`
- `sliceflow:ux-expert` in **slice** mode — **standard and critical** slices that change the UI (see step 2)

If the diff turns out riskier than its tier (e.g. a light fix that touches auth), use the higher tier's reviewers and tell the owner. For **critical** slices, offer a second-model review (another vendor's CLI on the same review package) before Gate 3; it's the owner's choice.

Give each: the base branch, the feature design path, the slice and its criterion IDs, and "the review package is in `.sliceflow-review/`; start with `design-excerpt.md`, open the full design only for what the excerpt lacks". Don't pass your own assessment or the build history: they should judge the result, not your reasoning. In the design, set the slice to `in review`.

## 4. Triage

One table: finding · reviewer · severity · decision (**fix** / **reject** with reason / **ask owner**). Fix the "fix" items. Never drop a finding silently: rejected ones go into the PR's known risks or to the owner. Don't interrupt the review for an **ask owner** item: finish fixing and re-checking first, then ask all of them together at Gate 3 in one round, each with your proposal. Reserve **ask owner** for what you may not decide (scope, a design decision, an accepted risk); a fix with an obvious answer is **fix**.

## 5. Gate again

After fixes, run `checks.all` again, then `checks.extra` (slower checks such as SAST in Docker; ask before the first run in a session if they are not pre-approved), and refresh the evidence table. Results must match the final state of the branch.

## 6. Gate 3 — ship to the owner's PR review

Show, in `language.docs`:

1. summary of the change and the triage table,
2. check results and the **evidence table** of the final state. If a criterion is not `passed`, say so first: the slice is not done, and the owner decides whether it ships anyway (record that decision in the design),
3. the proposed commit message (project conventions, no AI attribution unless the project wants it),
4. the PR description from `paths.prTemplate` (if any), opening with the section **For your review** (the owner's few minutes go here, so it comes first): the security reviewer's hotspots plus any place where you would want a second pair of eyes, at most 5, each as a link to the lines on the branch, what the code does in one sentence, and the yes/no question to answer; then one line of what needs no human look (generated files, tests that mirror the criteria, mechanical changes). If the slice touches no `humanReviewAreas`, say so in one line. Then the human-review checkboxes ticked from the security reviewer's list and the evidence table as its own section (add the section if the template has none). Add, if there are any: the decisions Claude took during the build (`.sliceflow-review/decisions.md`) under "Decisions made by Claude", and `pending` manual checks as unticked checkboxes under "For the owner to verify", at the top.

Then, by `ship.confirm`:

- **`pr-only`**: commit, push and open the PR without asking; the owner reviews the PR, which is Gate 3. Ask instead, as with `each`, when a criterion is `failed` or `not run` (a `pending` manual check is not a reason: it is in the PR as a to-do), a triage item is still **ask owner**, `ship.secretScan` is empty, or the owner said so in this session. The `ship-guard` hook scans the unpushed commits for secrets and blocks the push on findings: then remove the secret from the commits (not just the working tree), tell the owner, never print it, and never work around the hook.
- **`each`** (default when the key is missing): ask **commit, push and open the PR?** Each of these needs the owner's OK; the permission settings ask as well.

Before adding commits to a branch with an existing PR, check it isn't merged yet (`gh pr view`). Never merge. After the PR is opened, update the design **as it will read after the merge**: the slice `merged` with its PR number, "Current state" in at most three lines (next slice or "feature done"), and one line per reviewer under "Review" only if the slice's review changed the design. Commit and push that with the PR (if the project's CI runs on every push but skips drafts, open the PR as draft and mark it ready after this push). The branch reaches the base branch only through the merge, so the base branch is right from then on and needs no follow-up commit; if the PR is closed unmerged, `/sliceflow:build-slice` corrects the state when it resumes. The evidence table and the triage live in the PR, not in the design. Then delete `.sliceflow-review/`.
