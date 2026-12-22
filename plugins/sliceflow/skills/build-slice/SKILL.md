---
name: build-slice
description: Implement one slice of an approved feature design test-first on its own branch, or resume an interrupted one. Starts in plan mode; all questions for the owner come with the plan, whose approval is Gate 2; after that it works through without asking. Keeps the slice status in the design up to date; evidence goes to the review package and the PR, not into the design. Ends with all local checks green and goes straight on to the review.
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
- **Resuming?** If the slice status is not `pending`, treat "Current state" as a claim and check it against reality: does the branch exist, what was committed (`git log <base>..<branch>`), is there a PR and its state (`gh pr view`), what is uncommitted? Report differences, correct the design's state, then continue from the real state. A slice whose PR is merged is `merged`; don't add commits to it. A slice marked `merged` whose PR was closed unmerged is not: correct the state.
- Otherwise the working tree is clean (if not, ask what to do with the changes).

**Questions up front, then work through.** The owner is there when they start the slice and when the PR arrives, often not in between: a question in the middle of the build costs as long as they are away. So every question this slice needs comes with the plan, and after Gate 2 you don't ask.

## 1. Plan — Gate 2

Enter plan mode (`EnterPlanMode`). Read the slice, its acceptance criteria and the referenced rules/ADRs; explore the affected code (use `Explore` for broad searches). Write a plan of at most ~15 lines:

- files to create/change, contracts, migrations,
- per acceptance criterion (by ID) the test or manual check that will prove it, plus negative permission tests,
- order of steps,
- anything that deviates from the design. A deviation in criteria, solution or slices needs Gate 1 again (status back to `In review`); a smaller one goes into the decision log as delegated,
- **questions for the owner**: everything you'd otherwise ask during the build, found by thinking the steps through now (edge cases the criteria leave open, which of two existing patterns to follow, test data, manual checks only the owner can do). Ask them in one round (`AskUserQuestion`, at most 4) before presenting the plan, each with your proposal; facts you can look up are not questions. Nothing to ask is the normal case for a well-designed slice.

The plan-mode approval prompt is Gate 2. Nothing is edited before it.

## 2. Branch and state

Create the branch from an up-to-date base branch, named by `branchPattern`. One branch per slice. In the design: slice status `in progress`, and "Current state" with slice, branch and next action.

## 3. Build test-first, in thin steps

Per acceptance criterion: failing test → smallest change that passes → run the affected tests.

- Respect the architecture in CLAUDE.md (where domain logic lives, module entry points, contracts).
- Changed business rule, glossary term or decision → update the doc in the same branch.
- UI slice: solve each problem the pattern catalogue (`ux.patterns`) covers with its pattern. Update the rows the slice uses or introduces in the same branch: reference implementation, the places that use it, status `proposed` → `in use`. Places the design names for alignment are part of the slice; another place you notice solving a catalogued problem differently goes into its row as a known deviation, not into this slice.
- Generated files (migrations, lockfiles) only through their generator.
- The sliceflow hooks format and lint every edited file, and the typecheck runs when you finish a turn in which you edited code. Fix causes. Never add suppressions, `.skip`, or weaker assertions to get green.
- Independent parts that don't touch the same files (e.g. backend and frontend once the contract is fixed) may go to parallel subagents with `isolation: worktree`.
- **Decide, don't ask.** After Gate 2, settle implementation details yourself (naming, structure inside the module, which existing pattern to reuse, small UI details the design leaves open) by CLAUDE.md, the design and the surrounding code. Write each choice that a reviewer or the owner might question as one line to `.sliceflow-review/decisions.md`: it goes into the PR. Stop and ask only for what you may not decide: a deviation that needs Gate 1, anything irreversible or touching `grill.highRiskTopics` that the design doesn't settle, deleting data or other people's work.
- **Stuck?** If something can't be solved within the slice (missing dependency, broken tooling, an unanswered question), stop trying. Set the slice to `blocked`, write what blocks it and the next action into "Current state", and tell the owner. Blocked is a valid outcome; a faked green is not.

## 4. Local gate and evidence

Run every command in `checks.all`. Then write the evidence per criterion of this slice to `.sliceflow-review/evidence.md` (create the folder; it is gitignored and survives a `/clear`) and show it:

| Criterion | Evidence | Result |
| --------- | -------- | ------ |
| AC-01     | `<test file › test name>` or manual steps | passed / failed / pending / not run (reason) |

Rules: only what actually ran on the current state counts as passed. A manual check is `pending` until the owner confirms it; don't stop to ask for it now, it goes into the PR as a to-do for the owner (if you can run it yourself, e.g. with a browser tool, do so and record how). A criterion without evidence is never reported as done. The evidence table never goes into the feature design: `/sliceflow:review-slice` puts the final one into the PR description, which is its permanent home.

## 5. On to the review

Update "Current state" (next action: review; at most three lines) and report in one line: "Slice built, checks green, evidence: <n of m passed>."

- **Checks green and every criterion `passed` or a `pending` manual check**: continue in this session with the review. Read `${CLAUDE_SKILL_DIR}/../review-slice/SKILL.md` and follow it from its step 2 (its step 1, `checks.all`, just ran on this state), with the same base branch. Don't wait for the owner to type `/sliceflow:review-slice`. If the owner said to stop after the build, stop.
- **Otherwise** (a check red, a criterion `failed` or `not run`, the slice `blocked`): stop, say which and why, and name the next step.

Don't commit here: commit, push and PR happen at the end of the review (Gate 3, `ship.confirm`).
