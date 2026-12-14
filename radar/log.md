# Radar log

Every evaluated item, newest first. Verdict: propose · watch · reject.

| Date | Item | Link | Verdict | Why |
| ---- | ---- | ---- | ------- | --- |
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
| 2026-12-14 | Unhobbling agent harnesses; /doctor prompt-audit | https://claude.dev/blog/unhobbling-agent-harnesses/ | watch | No emphatic MUST/NEVER in plugins; run the audit once, full post not read |
| 2026-12-14 | Risk-based human review (PRs doubled every 45 days) | https://claude.dev/blog/our-prs-doubled-every-45-days/ | watch | Compare with tiers; listing summary only |
| 2026-12-14 | Auto mode ignores skill/command/agent hook approvals (2.1.345/346) | https://code.claude.com/docs/en/changelog | watch | Flow hooks are plugin-level, unaffected; keep it that way |
| 2026-12-14 | Plan mode suggested only when unclear (2.1.345) | https://code.claude.com/docs/en/changelog | reject | Check build-slice still enters plan mode |
| 2026-12-14 | Sandbox credentials off by default (2.1.341) | https://code.claude.com/docs/en/changelog | reject | Helps the secret-read gap already on watch |
| 2026-12-14 | accept-edits asks before mv (2.1.340) | https://code.claude.com/docs/en/changelog | reject | Flow has no headless runs |
| 2026-12-14 | Workflow resume (2.1.345) | https://code.claude.com/docs/en/changelog | reject | Workflows already on watch |
| 2026-12-14 | /code-review REVIEW.md in cloud (2.1.341) | https://code.claude.com/docs/en/changelog | reject | Native review still only watched |
| 2026-12-14 | Skill frontmatter 64 KB limit (2.1.340) | https://code.claude.com/docs/en/changelog | reject | Flow far below limit |
| 2026-12-14 | Claude Tag GA, WAG standard, multi-agent governance, Managed Agents | https://claude.com/blog | reject | Not relevant to flow |
