## Workflow

- Development follows the multipitch plugin: `/multipitch:architect` → `/multipitch:build-slice` → `/multipitch:review-slice`. Project profile: `.claude/multipitch.json`.
- Commit, push and PR creation only after the owner's explicit OK, each time: show summary, test result and commit message first. Never commit to the base branch; one branch per slice. Never merge.
- Mark statements in designs and ADRs as fact, assumption, proposal or open.
- Feature designs stay lean: one line per decision, current state in at most three lines; evidence per criterion goes into the PR description, not the design.
- New architecture decisions as ADRs in `docs/decisions/`, only when hard to reverse, surprising and a real trade-off.
