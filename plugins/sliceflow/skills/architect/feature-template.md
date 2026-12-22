# <Feature title>

- **Status:** Draft | In review | Approved (YYYY-MM-DD) | Dropped
- **Date:** YYYY-MM-DD
- **Decision maker:** <owner>
- **Tier:** standard | critical · **Form:** compact | full
- **References:** brief/spec §…, discovery notes, ADR-…, rules …

> Part 1 is frozen at approval, Part 2 changes only through Gate 1: changing acceptance criteria, solution or slices sets the status back to _In review_. Part 3 changes freely.
> **Compact form** (standard tier, at most 2 slices, no UX step, no new ADR): about one page. Delete the sections marked _(full)_ and keep the solution outline to three lines.
> **Full form:** stay under the size budget (`design.budgetKB`, default 15 KB). Over it, the feature is probably two features.

# Part 1 — What and why

## Problem

<Who has which problem, and how do we know (discovery note, customer statement, ticket)? 3–5 sentences.>

## Goals and non-goals

- **Goal:** <what is different for whom once this ships>
- **Non-goal:** <what this feature deliberately does not do, and why if it isn't obvious>

## Success signal _(full)_

<How we notice after release that it worked: an observable behaviour or a number. "Nothing beyond the acceptance criteria" is a valid answer.>

## Acceptance criteria

> At most two sentences per criterion. Needs more? It's two criteria, or the detail belongs in the test.

| ID    | Criterion (given … when … then …) | Planned evidence                                   |
| ----- | --------------------------------- | -------------------------------------------------- |
| AC-01 | …                                 | unit / integration / e2e test, or manual: <steps> |

## Domain rules _(full)_

| ID  | Rule | New/changed | Marker   |
| --- | ---- | ----------- | -------- |
| …   | …    | New         | proposal |

## UX _(full, only for features with a user interface)_

> Decisions on patterns go into the decision log.

- **Users and context:** <who, how often, device, situation, expertise; marker>
- **Main flows:**

```mermaid
flowchart LR
  start([Entry point]) --> step1[…] --> done([Goal reached])
  step1 -. error .-> recover[…]
```

| View | Empty | Loading | Error | Partial / large data | Success | Criteria |
| ---- | ----- | ------- | ----- | -------------------- | ------- | -------- |
| …    | …     | …       | …     | …                    | …       | AC-…     |

- **Patterns:** reused from the catalogue: <IDs>; new or changed: <problem → pattern (D…), source; catalogue row; places aligned or recorded as deviation>
- **Microcopy:** <key texts: errors, empty states, destructive actions, confirmations>
- **Accessibility:** <bar (e.g. WCAG 2.2 AA) and feature-specific needs: focus, keyboard path, announcements>
- **Visuals:** <wireframe | mockup | none> — <link to `<slug>-wireframes.html`, `<slug>-mockup.html` or Miro frame>
- **ux-expert research (YYYY-MM-DD):** <questions asked, key sources>

# Part 2 — How

## Solution outline

- **Affected modules:** …
- **Data model / migration:** …
- **API / contracts:** …
- **UI:** …

## Decision log

> One line per decision. A decision whose reasoning needs more than a line is an ADR candidate; otherwise shorten it. A changed decision replaces its row ("changed YYYY-MM-DD, was: …"); git keeps the history.

| #   | Decision | Chosen (alternatives) | Decided by                                  | Why · cost if wrong · reversible? |
| --- | -------- | --------------------- | ------------------------------------------- | --------------------------------- |
| D1  | …        | … (…, …)              | owner / accepted recommendation / delegated | …                                 |

## Slices

| Slice | Goal | Criteria     | Tier     | UI  | Human review | Status  | PR |
| ----- | ---- | ------------ | -------- | --- | ------------ | ------- | -- |
| A     | …    | AC-01, AC-02 | standard | yes | no           | pending | –  |

Status: pending · in progress · in review · blocked · merged

# Part 3 — State

## Current state

> At most three lines. Evidence per criterion lives in the slice's PR description, not here.

- **Active slice:** – · **Branch:** – · **PR:** –
- **Next action:** –
- **Blocked by:** –

## Open questions

| #   | Question | Type                                     | To                       | Blocks    |
| --- | -------- | ---------------------------------------- | ------------------------ | --------- |
| Q1  | …        | blocking / deferred (until …) / delegated | owner / customer / Claude | slice … |

## Review

> One line per reviewer: verdict, findings applied / rejected, the challenged recommendation and the owner's answer.

- architecture-reviewer (YYYY-MM-DD): …
- ux-expert (YYYY-MM-DD): …
