---
name: build-slice
description: Implement one slice of an approved feature design test-first on its own branch, or resume an interrupted one. Starts in plan mode; the plan approval is Gate 2. Keeps the slice status in the design up to date; evidence goes to the review package and the PR, not into the design. Ends with all local checks green and a hand-over to /sliceflow:review-slice.
argument-hint: "<path/to/feature-design.md>#<slice> | \"<light change description>\""
disable-model-invocation: true
---

# Build a slice

Slice: **$ARGUMENTS** · current branch: !`git branch --show-current`

Read `CLAUDE.md` and `.claude/sliceflow.json` (`checks.*`, `branchPattern` [slice/{feature}-{slice}], `baseBranch` [main], `language.*`).

## 0. Preconditions

**Light change** (the argument is a description, not a design): check it qualifies for **light** — local, easily reversible, no data model or contract change, nothing from `grill.highRiskTopics`. If not, stop and propose `/sliceflow:architect` with tier **critical** (touches a high-risk topic) or **standard** (otherwise). Tiers: light / standard / critical, defined in `/sliceflow:architect`. If it qualifies, there is no design: write the change's 1–3 acceptance criteria into the plan (step 1), skip the design-state updates, and continue at step 1. Escalate (stop, propose standard) as soon as it stops qualifying.

**Slice of a design:**

- The design's status is `Approved`. If it is `In review` or `Draft`, stop and send the owner to `/sliceflow:architect` (Gate 1).
- No **blocking** open question affects this slice, and every **deferred** question that names this slice is answered. Otherwise stop and list them.
- **Resuming?** If the slice status is not `pending`, treat "Current state" as a claim and check it against reality: does the branch exist, what was committed (`git log <base>..<branch>`), is there a PR and its state (`gh pr view`), what is uncommitted? Report differences, correct the design's state, then continue from the real state. A slice whose PR is merged is `merged`; don't add commits to it.
- Otherwise the working tree is clean (if not, ask what to do with the changes).

## 1. Plan — Gate 2

Enter plan mode (`EnterPlanMode`). Read the slice, its acceptance criteria and the referenced rules/ADRs; explore the affected code (use `Explore` for broad searches). Write a plan of at most ~15 lines:

- files to create/change, contracts, migrations,
- per acceptance criterion (by ID) the test or manual check that will prove it, plus negative permission tests,
- order of steps,
- anything that deviates from the design. A deviation in criteria, solution or slices needs Gate 1 again (status back to `In review`); a smaller one goes into the decision log as delegated.

The plan-mode approval prompt is Gate 2. Nothing is edited before it.

## 2. Branch and state

Create the branch from an up-to-date base branch, named by `branchPattern`. One branch per slice. In the design: slice status `in progress`, and "Current state" with slice, branch and next action.

## 3. Build test-first, in thin steps

Per acceptance criterion: failing test → smallest change that passes → run the affected tests.

- Respect the architecture in CLAUDE.md (where domain logic lives, module entry points, contracts).
- Changed business rule, glossary term or decision → update the doc in the same branch.
- Generated files (migrations, lockfiles) only through their generator.
- The sliceflow hooks format and lint every edited file, and the typecheck runs when you finish a turn in which you edited code. Fix causes. Never add suppressions, `.skip`, or weaker assertions to get green.
- Independent parts that don't touch the same files (e.g. backend and frontend once the contract is fixed) may go to parallel subagents with `isolation: worktree`.
- **Stuck?** If something can't be solved within the slice (missing dependency, broken tooling, an unanswered question), stop trying. Set the slice to `blocked`, write what blocks it and the next action into "Current state", and tell the owner. Blocked is a valid outcome; a faked green is not.

## 4. Local gate and evidence

Run every command in `checks.all`. Then write the evidence per criterion of this slice to `.sliceflow-review/evidence.md` (create the folder; it is gitignored and survives a `/clear`) and show it:

| Criterion | Evidence | Result |
| --------- | -------- | ------ |
| AC-01     | `<test file › test name>` or manual steps | passed / failed / pending / not run (reason) |

Rules: only what actually ran on the current state counts as passed. A manual check is `pending` until the owner confirms it. A criterion without evidence is never reported as done. The evidence table never goes into the feature design: `/sliceflow:review-slice` puts the final one into the PR description, which is its permanent home.

## 5. Hand over

Update "Current state" (next action: review; at most three lines) and say: "Slice built, checks green, evidence: <n of m passed>. Next: `/sliceflow:review-slice`." If any criterion is not `passed`, say which and why. Commit only per the project's commit rules (by default: show summary, test result and message, then wait for an explicit OK).
