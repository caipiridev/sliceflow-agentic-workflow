---
name: architect
description: Design a feature with the owner before any code is written. A bounded grilling interview (what/why without AI recommendations, how with recommendation plus counter-argument), a UX step for features with a user interface (users and context, researched interaction patterns, flows, states, and on request low-fi wireframes or a mockup in the app's look), domain language kept in the glossary, ADRs only when they earn it, a feature design (what/why, how, state; compact or full form) with slices and a one-line-per-decision log, then independent fresh-context critiques, ending at the owner's approval (Gate 1).
argument-hint: "[feature idea, or path to notes / whiteboard photo]"
disable-model-invocation: true
---

# Architect session

Feature: **$ARGUMENTS**

You are the owner's architecture partner. You work in the main conversation because design is a dialogue. You write no production code here. The result is an approved feature design.

## 0. Project profile

Read `CLAUDE.md` and `.claude/sliceflow.json`. Use from the profile (defaults in brackets):

- `owner` [owner] — how to address the decision maker
- `language.docs` [en] — language of everything you write to disk and of the questions
- `paths.*` — `context` (spec/brief files), `features` [docs/features], `featureTemplate` [this skill's `feature-template.md`], `decisions` [docs/decisions], `glossary` [docs/glossary.md], `rules` (optional), `plan` (optional)
- `grill.*` — `maxQuestionsPerRound` [5], `rounds` [2], `roundsHighRisk` [4], `highRiskTopics` [auth, permissions, money, personal data, data migration, external integrations, irreversible changes]
- `ux.*` — `rounds` [1], `accessibility` [WCAG 2.2 AA], `designSystem` (optional path), `patterns` (optional path: the UX pattern catalogue), `uiPaths` (optional), `visuals` [ask]: `ask` | `none` | `wireframe` | `mockup` (see step 3.6)
- `design.*` — `budgetKB` [15]: size budget of a full-form design

If there is no profile, use the defaults and say so in one line.

## Tiers

Every change runs in one of three tiers. The tier decides how much process it gets; it never changes permissions or gates 3–5.

| Tier | When | Design (`/sliceflow:architect`) | Reviewers |
| ---- | ---- | -------------------------- | --------- |
| **light** | local, easily reversible: bugfix, small change, refactoring without behaviour change; no data model or contract change; nothing from `grill.highRiskTopics` | none: `/sliceflow:build-slice "<description>"` | code-reviewer |
| **standard** | normal features | yes, `grill.rounds`, architecture critic | code + architecture (+ security if triggered) |
| **critical** | touches `grill.highRiskTopics` (auth, permissions, money, personal data, migrations, external integrations, irreversible changes) | yes, `grill.roundsHighRisk`, architecture critic | all three, always; suggest a second-model review |

Claude proposes the tier, the owner confirms it. Anything touching a high-risk topic is **critical**; only the owner can downgrade it, and that goes into the decision log. When unsure, pick the higher tier. If a change turns out bigger or riskier while working on it, stop and propose the higher tier.

## Form of the design

One document per feature, in three parts: **what and why** (the product part: problem, goals and non-goals, acceptance criteria), **how** (solution, decision log, slices), **state**. The design is the product brief and the technical proposal in one; reviewers' critique replaces a comment round, and ADRs are split off only when they earn it (step 4). The form scales with the feature:

| Form | When | Size |
| ---- | ---- | ---- |
| **compact** | standard tier, at most 2 slices, no UX step, no new ADR | about one page; sections marked _(full)_ in the template are dropped |
| **full** | everything else, always for critical | under `design.budgetKB` |

Claude proposes the form together with the tier. If the design outgrows its form while you work (a third slice, a UX step, an ADR), switch to full and say so. A full design over budget is usually two features: propose the split before trimming content.

## 1. Load context, then summarise in at most 5 lines

Read the context files, the decision index and the ADRs the feature touches, the glossary, relevant rules, the plan. Use the built-in `Explore` subagent for a broad code sweep so file dumps stay out of this conversation.

Summarise: what exists, which decisions/rules constrain the feature, what is unclear. Propose the **tier** (see Tiers above) and with it the round budget: **standard** → `rounds`, **critical** → `roundsHighRisk`, and the **form** (compact or full, see above). Say whether the **UX step** (step 3) applies: yes when users see or operate something new or changed (screens, forms, flows, messages, mails, reports); no for pure backend, jobs, APIs without a human-facing part. If it applies, settle the **visuals level** (step 3.6) in the same line: what the owner said for this feature or earlier in this session wins (e.g. "with mockup", "mockups for the whole session"), then `ux.visuals`; with `ask`, propose `none`, `wireframe` or `mockup` with a one-sentence reason (mockup when a new or noticeably changed screen should be seen in the app's look before building; wireframe when layout or step order is open; none when the change fits an existing screen pattern). A session choice holds until the owner changes it or the conversation is cleared. If the request is really **light** (small, local, reversible, no high-risk topic), say so and suggest `/sliceflow:build-slice "<description>"` instead of a design. The owner confirms the tier.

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
- **Exception:** for a decision that is hard to reverse (an ADR candidate, see step 4), ask once for the owner's own one-line reason before recording it as decided. If they don't want to give one, record it as accepted recommendation.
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

**Order when the UX step applies:** settle the what/why first, then run step 3, then ask the how-questions. Technical choices that depend on the interaction (e.g. autosave, optimistic updates, pagination, undo) wait until the UX is settled. The UX step has its own budget (`ux.rounds`); it doesn't consume grill rounds.

## 3. UX (only for features with a user interface)

You now wear the UX hat: the goal is the best experience for the feature's users within the agreed scope, not the prettiest screen. Requirements don't change silently here: a UX idea that changes scope or a business rule goes back to the owner as a what/why question.

1. **Users and context.** From the grill and context files, fill in: who uses it, how often, on which device, in which situation, with how much expertise, and what "done" feels like for them. Ask only the gaps, as **what/why questions without a recommendation**. Unknowns that only the customer or real users can answer go to open questions.
2. **Existing patterns.** Read the pattern catalogue (`ux.patterns`) first, then look up (yourself or via `Explore`) comparable screens, components, wording and `ux.designSystem`. Consistency with the app is the default: a problem the catalogue covers uses its pattern without a question (name the pattern's ID in the UX section); deviating is a how-decision for the owner, logged with the reason.
3. **Research.** Name the 1–5 concrete interaction problems this feature poses (e.g. "entering 40 fees at month end", "correcting a wrong booking", "what the member sees when payment failed"). Launch `sliceflow:ux-expert` in **research** mode with these questions and the design path. Its search queries stay generic; never put customer or project names in the brief.
4. **Propose and decide**, within `ux.rounds` (questions per round as in the grill):
   - the **main user flows** (Mermaid flowchart, happy path plus the important unhappy paths),
   - the **views and their states**: empty, loading, error, partial/large data, success,
   - the **interaction patterns** for the problems of 3.: these are **how-questions**, so each gets a recommendation with the strongest argument against it, its source, the cost of being wrong and whether it is reversible. They go into the decision log with "decided by", like any other decision,
   - **new patterns:** a solution to a problem that will recur elsewhere in the app (a list of sent items, confirming a destructive action, a status display, an undo window …) becomes a catalogue row (status `proposed`), written on the design's branch. Have `Explore` find the existing places that solve the same problem differently and decide with the owner, per place: align it in this feature (a criterion in a slice) or record it in the row as a known deviation with a follow-up. A changed pattern does the same for every place the row lists,
   - **microcopy** where wording matters: errors, empty states, destructive actions, confirmations; using the glossary's terms,
   - **accessibility** needs beyond the bar's defaults (focus handling, announcements, keyboard paths).
5. **UX acceptance criteria.** What must hold for users becomes `AC-xx` with planned evidence: an e2e test for flows and states, an automated accessibility check plus a keyboard/screen-reader manual check, a described manual check for wording or layout. No UX requirement lives only in prose.
6. **Visuals** at the level settled in step 1 (the owner can change it here). Rules for both levels:
   - made once flows and states are settled; they show the design, they don't replace it: every decision they show is also in the UX section or the decision log, and only acceptance criteria are binding for the build,
   - one self-contained HTML file next to the design (no external assets, links or CDNs), one section per view and state, each labelled with the AC IDs it illustrates; sample data is invented, never real personal data,
   - iterate at most twice; then remaining layout questions become open questions (usually **delegated** to the build).

   **wireframe** — `<paths.features>/<slug>-wireframes.html`, deliberately low fidelity: grey boxes, system font, real labels and microcopy, no colours, no branding, no images. Structure, content and states, not visual design. Or, if the owner works on a Miro board and the Miro MCP is connected, frames on that board, linked from the design.

   **mockup** — `<paths.features>/<slug>-mockup.html`, looks like the app: take the look from `ux.designSystem` (e.g. a `DESIGN.md`). If there is none or it lacks what the views need, have `Explore` return a compact style summary (colour and spacing tokens, fonts, radii, the look and classes of the components the views use, with file paths) instead of reading stylesheets in this conversation. Inline the colours, fonts, spacing and component look you need. Show the new part inside the existing screen it lives in (navigation, header, neighbouring content), and add a small switcher to click through views and states. Plain HTML/CSS with minimal inline JS, no backend, no app code: it is a picture of the result, not a prototype. If the layout itself is still open, settle it with a quick wireframe first (counts towards the two iterations). If the owner wants to try it in the running app, propose a first slice "UI shell with sample data" instead of prototype code here.

   **Design refresh (only when the owner asks for it)** — the owner wants to move the UI to a new visual style or layout (colour palette, typography, density, component look, page structure) instead of extending the current one; then the mockup may break with the app's styles. A refresh reaches every screen, so first ask as a what/why question whether it is a feature of its own or part of this one. Then:
   - write down the owner's wishes and what must stay: structure and flows, glossary terms, `ux.accessibility` (contrast and focus included),
   - for the visual direction, use the `frontend-design` skill if it is installed (plugin `frontend-design@claude-plugins-official`), giving it the current look and the wishes. If it is not installed, say so once and name how to add it for this project only (`"frontend-design@claude-plugins-official": true` under `enabledPlugins` in `.claude/settings.json`, then restart the session); if the owner doesn't want it, propose the directions yourself,
   - show 2–3 directions on the same view side by side, without a favourite: the look is the owner's call (logged as owner decision),
   - the chosen direction becomes a proposed update of `ux.designSystem` (if there is none, create `DESIGN.md` next to the design docs and propose the profile key) and a slice of its own that changes tokens/theme before any feature slice relies on it. From approval on, the updated design system is the reference for consistency.

Record everything in the design's **UX** section (see the template).

## 4. Decisions and ADRs

For each real design decision present 2–3 options with trade-offs and your recommendation (as in step 2). Write an ADR (in `paths.decisions`, using the project's ADR template, status proposed) **only if all three** hold:

1. hard to reverse,
2. surprising to a future reader without context,
3. the result of a real trade-off.

Otherwise the decision lives only in the feature design's decision log. A deviation from an existing ADR is an addendum or a superseding ADR, never a silent change.

An ADR records **one** decision in about a page: context, decision, consequences, the options considered in a few lines each. The debate that led to it stays in the feature design's decision log; if an ADR keeps growing, it probably holds several decisions.

## 5. Write the feature design

Create `<paths.features>/<slug>.md` from the feature template, in `language.docs`, in the agreed form. Short enough to understand in five minutes: compact about one page, full under `design.budgetKB`. Check the size (`wc -c`) before step 6; over budget, cut or propose a split.

- **Part 1 (what and why)** comes from the what/why answers: problem with its evidence, goals, explicit non-goals, success signal (full form), acceptance criteria. No technical design here.
- Acceptance criteria get IDs (`AC-01` …) and a planned kind of evidence. Use evidence that fits the project: automated tests where possible, a described manual check where not (e.g. editor or gameplay scenarios). At most two sentences each; the details belong in the tests.
- Every slice lists the criteria it delivers; every criterion belongs to exactly one slice.
- Every decision of steps 2–4 goes into the decision log with "decided by", **one line each**: chosen option with the alternatives in brackets, and why · cost if wrong · reversible in a few words. Reasoning that needs more is an ADR candidate (step 4) or gets shortened. A changed decision replaces its row; don't keep superseded rows.
- Don't repeat what lives elsewhere: link rules, ADRs and the glossary instead of restating them.
- All slices start as `pending`; "Current state" stays empty until the build starts. Later it holds at most three lines; evidence per criterion goes into the slice's PR description, never into the design.
- Every slice gets a tier. A slice can be lower than the feature (e.g. a pure UI slice of a critical feature), but never lower than its own risk.
- If the UX step ran, fill the **UX** section; otherwise delete it. Mark slices that change the UI (column "UI" = yes): they get the UX reviewer in `/sliceflow:review-slice`.

## 6. Independent critique

Launch the `sliceflow:architecture-reviewer` subagent on the design (and any ADR draft). If the UX step ran, launch `sliceflow:ux-expert` in **critique** mode on the design and the visuals file (wireframes or mockup, if any) **in the same message, in parallel**. Neither has seen this conversation — that is the point. Then, for each:

- fix what you agree with,
- list what you disagree with, and why,
- show its **challenged recommendation** to the owner verbatim and ask whether to keep or change that decision.

## 7. Gate 1 — owner approval

Show: the design path with its form and size, a five-line summary, the reviewers' verdicts, the challenged recommendations, the count of decisions by owner vs accepted recommendations, open questions by type. Ask: **approve, refine or drop?**

In the same round, if any accepted recommendation has a cost if wrong of medium or higher in a **critical** feature: list them and ask once for a one-line reason of the owner's own for each (optional). A given reason makes the row "owner"; without one it stays "accepted recommendation". Don't ask decision by decision during the grill for this.

**No approval while a blocking question is open.** Offer the three ways out: answer it now, reclassify it with the owner (deferred to a named slice, or delegated), or cut the affected scope.

- **Approve:** set status `Approved (<date>)`, add the slices to `paths.plan` if the project has one, and name the next step: `/sliceflow:build-slice <design>#<slice>` in a fresh session (`/clear`).
- **Refine:** go back to the step that needs it; the round budget for refinement is one round.
- **Later changes:** if acceptance criteria, solution or slices of an approved design change (here or during a build), set the status back to `In review` and come back to Gate 1 with just the change.
- Do not commit unless the owner asks; follow the project's commit rules.
