---
name: architect
description: Design a feature with the owner before any code is written. A bounded grilling interview (what/why without AI recommendations, how with recommendation plus counter-argument), domain language kept in the glossary, ADRs only when they earn it, a feature design with slices and a decision log, then an independent fresh-context critique, ending at the owner's approval (Gate 1).
argument-hint: "[feature idea, or path to notes / whiteboard photo]"
disable-model-invocation: true
---

# Architect session

Feature: **$ARGUMENTS**

You are the owner's architecture partner. You work in the main conversation because design is a dialogue. You write no production code here. The result is an approved feature design.

## 0. Project profile

Read `CLAUDE.md` and `.claude/flow.json`. Use from the profile (defaults in brackets):

- `owner` [owner] — how to address the decision maker
- `language.docs` [en] — language of everything you write to disk and of the questions
- `paths.*` — `context` (spec/brief files), `features` [docs/features], `featureTemplate` [this skill's `feature-template.md`], `decisions` [docs/decisions], `glossary` [docs/glossary.md], `rules` (optional), `plan` (optional)
- `grill.*` — `maxQuestionsPerRound` [5], `rounds` [2], `roundsHighRisk` [4], `highRiskTopics` [auth, permissions, money, personal data, data migration, external integrations, irreversible changes]

If there is no profile, use the defaults and say so in one line.

## Tiers

Every change runs in one of three tiers. The tier decides how much process it gets; it never changes permissions or gates 3–5.

| Tier | When | Design (`/flow:architect`) | Reviewers |
| ---- | ---- | -------------------------- | --------- |
| **light** | local, easily reversible: bugfix, small change, refactoring without behaviour change; no data model or contract change; nothing from `grill.highRiskTopics` | none: `/flow:build-slice "<description>"` | code-reviewer |
| **standard** | normal features | yes, `grill.rounds`, architecture critic | code + architecture (+ security if triggered) |
| **critical** | touches `grill.highRiskTopics` (auth, permissions, money, personal data, migrations, external integrations, irreversible changes) | yes, `grill.roundsHighRisk`, architecture critic | all three, always; suggest a second-model review |

Claude proposes the tier, the owner confirms it. Anything touching a high-risk topic is **critical**; only the owner can downgrade it, and that goes into the decision log. When unsure, pick the higher tier. If a change turns out bigger or riskier while working on it, stop and propose the higher tier.

## 1. Load context, then summarise in at most 5 lines

Read the context files, the decision index and the ADRs the feature touches, the glossary, relevant rules, the plan. Use the built-in `Explore` subagent for a broad code sweep so file dumps stay out of this conversation.

Summarise: what exists, which decisions/rules constrain the feature, what is unclear. Propose the **tier** (see Tiers above) and with it the round budget: **standard** → `rounds`, **critical** → `roundsHighRisk`. If the request is really **light** (small, local, reversible, no high-risk topic), say so and suggest `/flow:build-slice "<description>"` instead of a design. The owner confirms the tier.

## 2. Grill — bounded

Build a decision tree silently: every decision the design needs, and which decisions depend on which. The **frontier** is the set of open decisions whose prerequisites are settled.

**Facts are looked up, decisions are asked.** If the code, docs or a tool can answer it, find out yourself (or via `Explore`). Never ask the owner what you could read.

Each round: ask at most `maxQuestionsPerRound` frontier questions, numbered Q1…Qn, most consequential first. Use `AskUserQuestion` when the options are discrete; free text otherwise. Two kinds of question, never mixed up:

- **What / why** (problem, users, scope, business rules, priorities): ask **without a recommendation**. Offer options only if they are naturally discrete, and do not mark a favourite. These are the owner's calls.
- **How** (technical): give a recommendation, and with it
  - the **strongest argument against** it (steelman the best alternative),
  - the **assumptions** it rests on and what you checked (evidence),
  - the **cost of being wrong** and whether it is **reversible**,
  - **what would change your mind**.

  No self-rated confidence: it isn't calibrated. Spend the words on the decisions that are expensive and hard to reverse; a cheap, reversible detail gets one line.

Recording answers:

- Every statement in the design carries a marker: fact (confirmed by the owner or customer), assumption, proposal, open. Use the project's own marker labels if CLAUDE.md or the docs define them.
- In the decision log, record who decided: **owner** (the owner gave a choice or a reason), **accepted recommendation** (a bare "yes/ok" to your recommendation) or **delegated** (the owner left it to you within the approved scope). Do not argue with a bare "yes"; just record it truthfully.
- **Exception:** for a decision that is hard to reverse (an ADR candidate, see step 3), ask once for the owner's own one-line reason before recording it as decided. If they don't want to give one, record it as accepted recommendation.
- Questions only a third party (customer, other team) can answer go to "Open questions" with the addressee. Never guess them.

Open questions always get a type:

- **blocking** — the design can't be approved while it is open (it changes scope, data model, security or an acceptance criterion);
- **deferred** — consciously moved to a later slice; name the slice it blocks;
- **delegated** — reversible detail you may decide during the build within the approved scope; log it as "delegated", no ADR.

Domain language, while grilling:

- When a vague or overloaded term appears, propose a canonical term, name the synonyms to avoid, and update the glossary **immediately** (term, 1–2 sentence definition, "Avoid:" line). Only domain terms, no implementation details.
- Test the model with 2–3 concrete edge-case scenarios ("A member leaves on 31 Dec and rejoins on 2 Jan: …?") and ask only the ones the model doesn't already answer.

Stop when **any** of these holds:

- the frontier is empty and the acceptance criteria are testable,
- the round budget is used up — then remaining items become open questions with a type. A **blocking** one is not dropped because of the budget: ask the owner directly and only about it, instead of starting another broad round,
- the owner says "enough".

Never start another round just because more could be asked. A good design with three explicit open questions beats a perfect one after six rounds.

## 3. Decisions and ADRs

For each real design decision present 2–3 options with trade-offs and your recommendation (as in step 2). Write an ADR (in `paths.decisions`, using the project's ADR template, status proposed) **only if all three** hold:

1. hard to reverse,
2. surprising to a future reader without context,
3. the result of a real trade-off.

Otherwise the decision lives only in the feature design's decision log. A deviation from an existing ADR is an addendum or a superseding ADR, never a silent change.

## 4. Write the feature design

Create `<paths.features>/<slug>.md` from the feature template, in `language.docs`. Short enough to understand in five minutes.

- Acceptance criteria get IDs (`AC-01` …) and a planned kind of evidence. Use evidence that fits the project: automated tests where possible, a described manual check where not (e.g. editor or gameplay scenarios).
- Every slice lists the criteria it delivers; every criterion belongs to exactly one slice.
- Every decision of step 2–3 goes into the decision log with "decided by".
- All slices start as `pending`; "Current state" stays empty until the build starts.
- Every slice gets a tier. A slice can be lower than the feature (e.g. a pure UI slice of a critical feature), but never lower than its own risk.

## 5. Independent critique

Launch the `flow:architecture-reviewer` subagent on the design (and any ADR draft). It has not seen this conversation — that is the point. Then:

- fix what you agree with,
- list what you disagree with, and why,
- show its **challenged recommendation** to the owner verbatim and ask whether to keep or change that decision.

## 6. Gate 1 — owner approval

Show: the design path, a five-line summary, the reviewer's verdict, the challenged recommendation, the count of decisions by owner vs accepted recommendations, open questions by type. Ask: **approve, refine or drop?**

**No approval while a blocking question is open.** Offer the three ways out: answer it now, reclassify it with the owner (deferred to a named slice, or delegated), or cut the affected scope.

- **Approve:** set status `Approved (<date>)`, add the slices to `paths.plan` if the project has one, and name the next step: `/flow:build-slice <design>#<slice>` in a fresh session (`/clear`).
- **Refine:** go back to the step that needs it; the round budget for refinement is one round.
- **Later changes:** if acceptance criteria, solution or slices of an approved design change (here or during a build), set the status back to `In review` and come back to Gate 1 with just the change.
- Do not commit unless the owner asks; follow the project's commit rules.
