# Radar log

Every evaluated item, newest first. Verdict: propose · watch · reject.

| Date | Item | Link | Verdict | Why |
| ---- | ---- | ---- | ------- | --- |
| 2026-12-21 | /eval-builder (2.1.347) + AI-native SDLC eval recipe | https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start | watch | Seed evals from review misses after 3–5 slices; /eval-builder covers only native /code-review |
| 2026-12-21 | Honeytokens (read in full) | https://www.anthropic.com/research/honeytokens | reject | Needs Claude Enterprise inference hooks and a server; not a Claude Code hook |
| 2026-12-21 | Auto mode ignores skill/agent hook approvals; checks hook script edits (2.1.345/346) | https://code.claude.com/docs/en/changelog | reject | Flow hooks are plugin-level; no skill/agent hooks |
| 2026-12-21 | Auto mode sees permissions.deny (2.1.353) | https://code.claude.com/docs/en/changelog | reject | Fits existing deny rules; no change |
| 2026-12-21 | $N argument and xargs permission changes (2.1.347/348) | https://code.claude.com/docs/en/changelog | reject | Flow uses only $ARGUMENTS; no rm/sed rules |
| 2026-12-21 | Plan mode picks Explore/Plan itself, asks more (2.1.345/347) | https://code.claude.com/docs/en/changelog | reject | Compatible with build-slice; observe only |
| 2026-12-21 | /code-review --stack, minor findings hidden (2.1.348/352) | https://code.claude.com/docs/en/changelog | reject | Native review stays on watch |
| 2026-12-21 | Workflows resume without rerunning finished agents (2.1.345/353) | https://code.claude.com/docs/en/changelog | reject | Workflows still on watch |
| 2026-12-21 | Rethinking Claude Code best practices (claude.dev, secondary reads) | https://claude.dev/blog/rethinking-claude-code-best-practices/ | reject | Confirms current practice; flow has no IMPORTANT/NEVER lines |
| 2026-12-21 | AI-native SDLC metrics and shadow-mode reviewers | https://claude.com/resources/articles/the-path-to-an-ai-native-sdlc-where-and-how-to-start | reject | Merged into the evals watch item; promotional |
| 2026-12-21 | Skills from MCP servers GA, pluginRedirects, plugin sign-in (2.1.352/353, blog) | https://code.claude.com/docs/en/changelog | reject | Not relevant to flow |
| 2026-12-21 | Multi-agent governance (Anthropic research) | https://www.anthropic.com/research/multi-agent-governance | reject | Research on agent groups, no concrete practice for flow |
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
