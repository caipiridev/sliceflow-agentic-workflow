---
name: build-slice
description: Implement one slice of an approved feature design test-first on its own branch. Starts in plan mode; the plan approval is Gate 2. Ends with all local checks green and a hand-over to /flow:review-slice.
argument-hint: "<path/to/feature-design.md>#<slice>"
disable-model-invocation: true
---

# Build a slice

Slice: **$ARGUMENTS** · current branch: !`git branch --show-current`

Read `CLAUDE.md` and `.claude/flow.json` (`checks.*`, `branchPattern` [slice/{feature}-{slice}], `baseBranch` [main], `language.*`).

## 0. Preconditions

- The design's status is approved. If not, stop and suggest `/flow:architect`.
- The working tree is clean (otherwise ask what to do with the changes).
- Open questions that block this slice are answered. If not, stop and list them.

## 1. Plan — Gate 2

Enter plan mode (`EnterPlanMode`). Read the slice, its acceptance criteria and the referenced rules/ADRs; explore the affected code (use `Explore` for broad searches). Write a plan of at most ~15 lines:

- files to create/change, contracts, migrations,
- one test per acceptance criterion, plus negative permission tests,
- order of steps,
- anything that deviates from the design (needs the owner's explicit OK, and goes into the design's decision log).

The plan-mode approval prompt is Gate 2. Nothing is edited before it.

## 2. Branch

Create the branch from an up-to-date base branch, named by `branchPattern`. One branch per slice.

## 3. Build test-first, in thin steps

Per acceptance criterion: failing test → smallest change that passes → run the affected tests.

- Respect the architecture in CLAUDE.md (where domain logic lives, module entry points, contracts).
- Changed business rule, glossary term or decision → update the doc in the same branch.
- Generated files (migrations, lockfiles) only through their generator.
- The flow hooks format and lint every edited file and block the end of your turn while the typecheck fails. Fix causes. Never add suppressions, `.skip`, or weaker assertions to get green.
- Independent parts that don't touch the same files (e.g. backend and frontend once the contract is fixed) may go to parallel subagents with `isolation: worktree`.

## 4. Local gate

Run every command in `checks.all` and report the results. All green before moving on.

## 5. Hand over

"Slice built, checks green. Next: `/flow:review-slice`." Commit only per the project's commit rules (by default: show summary, test result and message, then wait for an explicit OK).
