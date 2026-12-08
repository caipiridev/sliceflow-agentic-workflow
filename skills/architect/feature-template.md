# <Feature title>

- **Status:** Draft | In review | Approved (YYYY-MM-DD) | Dropped
- **Date:** YYYY-MM-DD
- **Decision maker:** <owner>
- **Tier:** standard | critical
- **References:** brief/spec §…, discovery notes, ADR-…, rules …

> Changing acceptance criteria, solution or slices after approval sets the status back to _In review_: Gate 1 again. Status, current state and evidence may change freely.

## Problem and goal

<Who has which problem? What is different once this ships? 3–5 sentences.>

## Acceptance criteria

| ID    | Criterion (given … when … then …) | Planned evidence                                   |
| ----- | --------------------------------- | -------------------------------------------------- |
| AC-01 | …                                 | unit / integration / e2e test, or manual: <steps> |

## Out of scope

- …

## Domain rules

| ID  | Rule | New/changed | Marker   |
| --- | ---- | ----------- | -------- |
| …   | …    | New         | proposal |

## UX

> Only for features with a user interface; delete otherwise. Decisions on patterns go into the decision log.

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

- **Patterns:** <problem → chosen pattern (D…), source>
- **Microcopy:** <key texts: errors, empty states, destructive actions, confirmations>
- **Accessibility:** <bar (e.g. WCAG 2.2 AA) and feature-specific needs: focus, keyboard path, announcements>
- **Wireframes:** <link to `<slug>-wireframes.html` or Miro frame, or "none">
- **ux-expert research (YYYY-MM-DD):** <questions asked, key sources>

## Solution outline

- **Affected modules:** …
- **Data model / migration:** …
- **API / contracts:** …
- **UI:** …

## Decision log

| #   | Decision | Chosen | Alternatives | Decided by                                | Reason · assumptions · cost if wrong · reversible? |
| --- | -------- | ------ | ------------ | ----------------------------------------- | -------------------------------------------------- |
| D1  | …        | …      | …            | owner / accepted recommendation / delegated | …                                                  |

## Slices

| Slice | Goal | Criteria     | Tier     | UI  | Human review | Status  |
| ----- | ---- | ------------ | -------- | --- | ------------ | ------- |
| A     | …    | AC-01, AC-02 | standard | yes | no           | pending |

Status: pending · in progress · in review · blocked · merged

## Current state

- **Active slice:** – · **Branch:** – · **PR:** –
- **Next action:** –
- **Blocked by:** –

## Open questions

| #   | Question | Type                                     | To                       | Blocks    |
| --- | -------- | ---------------------------------------- | ------------------------ | --------- |
| Q1  | …        | blocking / deferred (until …) / delegated | owner / customer / Claude | slice … |

## Review

- architecture-reviewer (YYYY-MM-DD): <verdict; findings applied / rejected with reason; challenged recommendation and the owner's response>
- ux-expert (YYYY-MM-DD): <verdict; findings applied / rejected with reason; challenged recommendation and the owner's response>
