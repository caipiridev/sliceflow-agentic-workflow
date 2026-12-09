# Multipitch radar

A weekly cloud routine scans for new developments in agentic software development and proposes changes to multipitch. It never changes the plugin itself: it writes a short report and opens a PR. I decide what to adopt (same gates as everything else).

## Instructions for the routine

You start with no context. Do this:

1. **Read** `docs/guide.md` (the current workflow and its principles), `radar/sources.md` (where to look) and `radar/log.md` (what was already evaluated; never report an item twice unless something material changed).
2. **Scan** the sources for anything published since the date of the last report in `radar/reports/` (or the last 14 days if there is none). Use web search for the topics listed in `sources.md` as well.
3. **Filter hard.** An item qualifies only if it would plausibly change how multipitch works: a new Claude Code feature or setting, a new concept or pattern for agentic development, a widely adopted skill or plugin, evidence that one of our practices is outdated or harmful. Skip announcements without substance, opinion pieces without a concrete practice, and anything only one blog claims (unless it is official documentation or a changelog).
4. **Judge each candidate** against the principles in `docs/guide.md` section 1 and against three goals: state of the art, efficient (time and tokens), highly usable for one owner. Prefer removing or simplifying over adding.
5. **Write** `radar/reports/YYYY-MM-DD.md` (template below), **at most 5 items**, best first. If nothing qualifies, write a three-line report saying so; that is a good outcome.
6. **Append** every evaluated item (adopted or not) to `radar/log.md`: date, title, link, verdict (propose / watch / reject) and one line why.
7. **Do not edit** anything outside `radar/`. Commit on a branch `radar/YYYY-MM-DD`, push, and open a pull request titled `Multipitch radar YYYY-MM-DD` whose body is the report. If opening a PR is not possible, push the branch and say so in the final message.

## Report template

```markdown
# Multipitch radar YYYY-MM-DD

Scanned: <sources and period>. Candidates seen: <n>. Reported: <n>.

## 1. <title>  — propose | watch

- **What:** <2–3 sentences, with link(s)>
- **Evidence:** official / several independent sources / single source
- **Affects multipitch:** <skill, agent, hook, profile key, guide section>
- **Proposed change:** <concrete: what to add, change or remove>
- **Cost / benefit:** <effort, token or time impact, usability impact>
- **Risk:** <what could go wrong; what we would lose>

## No-change items

- <one line each for notable things deliberately not proposed>
```
