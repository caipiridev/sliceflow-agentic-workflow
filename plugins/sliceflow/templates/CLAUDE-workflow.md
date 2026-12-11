## Workflow

- Development follows the sliceflow plugin: `/sliceflow:architect` → `/sliceflow:build-slice` → `/sliceflow:review-slice`. Project profile: `.claude/sliceflow.json`.
- Commit, push and PR per `ship.confirm` in `.claude/sliceflow.json`: `pr-only` = without asking, at the end of `/sliceflow:review-slice`, the owner reviews the PR; `each` = only after the owner's explicit OK, each time, with summary, test result and commit message shown first. Never commit to the base branch; one branch per slice. Never merge. If the secret scan blocks a push, remove the secret from the commits and tell the owner; never bypass it.
- Mark statements in designs and ADRs as fact, assumption, proposal or open.
- Feature designs stay lean: one line per decision, current state in at most three lines; evidence per criterion goes into the PR description, not the design.
- New architecture decisions as ADRs in `docs/decisions/`, only when hard to reverse, surprising and a real trade-off.
