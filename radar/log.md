# Radar log

Every evaluated item, newest first. Verdict: propose · watch · reject.

| Date | Item | Link | Verdict | Why |
| ---- | ---- | ---- | ------- | --- |
| 2026-12-28 | Plan mode: Claude decides on Explore/Plan agents, more questions (2.1.345/347) | https://code.claude.com/docs/en/changelog | watch | build-slice relies on plan mode; verify once |
| 2026-12-28 | git status/diff/log ask first (2.1.349) | https://code.claude.com/docs/en/changelog | watch | Template allows them; verify allow rules still win |
| 2026-12-28 | /code-review stack, nits, compiler-error filter; /eval-builder (2.1.347-353) | https://code.claude.com/docs/en/changelog | watch | Native review maturing; no equivalent to tiered reviewers |
| 2026-12-28 | Opus 5.6 / Sonnet 5.6 + model eval posts | https://claude.com/blog | watch | Agents pin model aliases; check no regression |
| 2026-12-28 | Bash allow rules no longer cover xargs (2.1.347) | https://code.claude.com/docs/en/changelog | reject | Flow uses no xargs |
| 2026-12-28 | disableAllHooks overrides project; auto mode ignores skill-hook approvals (2.1.353/345) | https://code.claude.com/docs/en/changelog | reject | Flow not on auto mode; consistent with principle 2 |
| 2026-12-28 | Subagent limit 64, subagent/workflow resume (2.1.341-353) | https://code.claude.com/docs/en/changelog | reject | No flow change |
| 2026-12-28 | sandbox.filesystem.ask (2.1.354) | https://code.claude.com/docs/en/changelog | reject | Sandbox already on watch |
| 2026-12-28 | accept-edits asks before mv; 64 KB frontmatter limit (2.1.340) | https://code.claude.com/docs/en/changelog | reject | Irrelevant |
| 2026-12-28 | AI-native SDLC path/playbook | https://claude.com/blog | reject | Organisational advice, no concrete practice |
| 2026-12-28 | How the Claude Code team uses Artifacts | https://claude.com/blog | reject | Not a flow practice |
| 2026-12-28 | Matt Pocock skills (no dated changes visible) | https://github.com/mattpocock/skills | reject | Nothing new identifiable |
| 2026-12-03 | /code-review follows REVIEW.md (2.1.334) | https://code.claude.com/docs/en/changelog | watch | Possible native home for review rules; flow reviewers are own subagents |
| 2026-12-03 | Cloud sessions load plugins; hooks using ../ fail (2.1.335) | https://code.claude.com/docs/en/changelog | reject | Flow hooks use CLAUDE_PLUGIN_ROOT only; init skill's ../ path worth a cloud test |
| 2026-12-03 | PreSkillShellCommand hook (2.1.332) | https://code.claude.com/docs/en/changelog | reject | Only one harmless inline git command in skills |
| 2026-12-03 | Interrupt hook event (2.1.335) | https://code.claude.com/docs/en/changelog | reject | No use in flow |
| 2026-12-03 | Auto-compact default ~400K (2.1.334) | https://code.claude.com/docs/en/changelog | reject | Setting, not a workflow change |
| 2026-12-03 | Messages API to Rust (Anthropic engineering) | https://www.anthropic.com/engineering | reject | Unrelated to flow |
| 2026-12-03 | grill-with-docs (Matt Pocock) | https://github.com/mattpocock/skills | adopted (adapted) | Ideas built into /flow:architect with budget and provenance |
| 2026-12-03 | wayfinder (Matt Pocock) | https://github.com/mattpocock/skills | watch | Multi-session epics as issues; overkill for single features |
| 2026-12-03 | Dynamic workflows (.claude/workflows) | https://code.claude.com/docs/en/workflows | watch | Useful for large fan-outs; reviews fit in a skill for now |
| 2026-12-03 | External review of flow v0.1 (ChatGPT) | docs/reviews/2026-12-03-chatgpt-review.md | adopted (adapted) | R1–R7 implemented in 0.2 with changes; R8 evals deferred |
| 2026-12-03 | Bash sandbox (denyRead, network allowlist) | https://code.claude.com/docs/en/sandboxing | watch | Closes grep -r secret gap (tested); network restriction too disruptive as default |
| 2026-12-03 | Plugin evals (claude plugin eval) | https://code.claude.com/docs/en/plugin-evals | watch | Adopt after 3–5 real slices; cost 6 runs per case |
| 2026-12-07 | Skills run in background; `background: false` (2.1.337) | https://code.claude.com/docs/en/changelog | propose | Protect interactive gate skills from detaching |
| 2026-12-07 | Honeytokens to contain agents (Claude blog) | https://claude.com/blog | watch | Possible cheap detective control; read post first |
| 2026-12-07 | /code-review REVIEW.md fixes (2.1.336/337) | https://code.claude.com/docs/en/changelog | reject | Bugfix; native review still only watched |
| 2026-12-07 | Plugin install by git address, live plugin load (2.1.337) | https://code.claude.com/docs/en/changelog | reject | Convenience, no flow change |
| 2026-12-07 | plugin validate warns on bin/; plugin eval load fix (2.1.336) | https://code.claude.com/docs/en/changelog | reject | Flow has no bin/; evals already on watch |
| 2026-12-07 | Auto mode checks more Bash; claude -p exit on unchecked (2.1.336/337) | https://code.claude.com/docs/en/changelog | reject | Flow doesn't use auto mode or -p |
| 2026-12-07 | IDC study on Claude Code business value | https://claude.com/blog | reject | Marketing, no practice |
