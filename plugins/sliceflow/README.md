# sliceflow

An agentic development workflow for Claude Code. Claude designs, builds and reviews; you decide at five fixed gates. Each feature is designed once, cut into thin vertical slices, and every slice is planned, built test-first and reviewed by read-only subagents with a fresh context before you approve the pull request.

Full guide: [docs/guide.md](https://github.com/caipiridev/sliceflow-agentic-workflow/blob/main/docs/guide.md) · one-page overview: [sliceflow.caipiri.dev](https://sliceflow.caipiri.dev)

## Requirements

Claude Code, `git` and `jq`. Without `jq` or a project profile the hooks do nothing.

## Commands

| Command | What it does |
| ------- | ------------ |
| `/sliceflow:init` | Once per project: reads the stack, asks up to four questions, proposes the project profile, permission rules and docs folders. After a plugin update, run it again: it proposes only what the project is missing |
| `/sliceflow:architect "<feature>"` | Bounded interview, UX step for user-facing features, one feature design with acceptance criteria and slices, independent critique, your approval (gate 1) |
| `/sliceflow:build-slice <design>#<slice>` | Plan mode (gate 2), then a test-first build of one slice |
| `/sliceflow:review-slice` | Parallel read-only reviewers by risk tier, fixes, PR (gate 3); runs on its own after a green build |

## Examples

```text
/sliceflow:init
/sliceflow:architect "Members can download their invoices of the last 12 months as one PDF"
/sliceflow:build-slice docs/features/invoice-download.md#A
/sliceflow:review-slice
/sliceflow:build-slice "Fix: the date filter on the bookings list ignores the end date"
```

The last one is a small, reversible change: it skips the design and gets a code review only.

## What sliceflow does in your project

- **Hooks.** After every `Edit` or `Write`, a hook runs the format and lint commands that your `.claude/sliceflow.json` names for the edited file, and returns lint errors to Claude. When Claude finishes a turn in which it edited matching files, a hook runs your typecheck command; your own uncommitted changes don't trigger it. To know which files Claude edited, the hooks keep a small list per session in `.git/sliceflow/` (never committed, deleted after two days). The commands come only from your own profile; without a profile the hooks exit at once. They make no network calls.
- **Ship guard.** Before `git push` or `gh pr create`, a hook runs the secret scan your profile names (`ship.secretScan`, gitleaks in the template) over the commits not yet on any remote and blocks the command on findings. With `ship.confirm: "pr-only"` it also blocks commit and push on the base branch.
- **Permission settings.** `/sliceflow:init` proposes changes to `.claude/settings.json` and writes them only after you agree: commit, push and PR creation `allow`ed with `ship.confirm: "pr-only"` (you review the PR) or `ask` with `"each"`; `deny` rules for merging, deploy and infrastructure commands, reading or editing secret files, and editing lockfiles. It merges with existing settings and never removes your rules.
- **Files.** The skills write feature designs, ADRs, the glossary and optional wireframe or mockup HTML files into your docs folders. Production code is written only by `/sliceflow:build-slice`, after you approve its plan.
- **Subagents.** `architecture-reviewer`, `code-reviewer`, `security-reviewer` and `ux-expert` can read files but cannot run a shell or edit anything. Only `ux-expert` uses web search and fetch, with generic queries that never contain project or customer names; it treats web pages as data, not instructions.
- **No data collection.** sliceflow has no telemetry, no remote service of its own and stores nothing outside your repository.

## License

MIT
