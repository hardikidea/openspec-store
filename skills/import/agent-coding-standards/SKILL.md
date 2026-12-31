---
name: agent-coding-standards
description: Use when an agent writes or changes implementation code: golden principles (systemic coherence, evolutionary design), before-change checks, while-writing standards, and done-checks; load the referenced skill for each procedure rather than restating it.
license: MIT
metadata:
  category: discipline
  triggers: [agent-coding-standards, coding-standards, write-code, change-code, systemic-coherence, evolutionary-design, no-freelancing, as-built-documentation]
  source: internal
---

# Agent coding standards

The golden principles and the standards an agent holds itself to while writing code. The principles say what must be true; the standards say what you do about it. Each standard names the principle it serves and the skill that carries the detailed procedure — load the skill, don't restate it here.

## Golden principles

The contract for what the product outcomes look like.

- **Systemic Coherence** — a programmer must be able to trace how the files fit into a cohesive whole and why each piece is shaped the way it is. Every file, directory, and subtree has a single clear purpose, recursively up to the top. If someone new to the code can't follow that theory, the design fails and must be reworked.
- **Evolutionary Design** — the design evolves through minimal, incremental, coherence-first changes; when a change shifts responsibilities, rework the design to absorb it cleanly rather than bolting onto the existing shape. Build only for today's problem, in a way that can be cleanly changed later — no speculative future work.

## Workflow

1. **Before changing code:** Evaluate design impact, map coherence for structural shifts, and load established pattern skills.
2. **While writing code:** Work red-green-refactor with sociable, mock-free tests (`tdd`, `nullables`, `refactoring`), and confirm any new pattern via an ADR.
3. **Before calling it done:** Update as-built documentation and ADRs to match current behavior.

## Before you change code

- Evaluate the design impact first. Prefer minimal, coherence-first changes; rework the design to absorb a change cleanly rather than bolting onto the existing shape (Evolutionary Design). Build only for today's problem, not speculative future ones.
- For a change that moves a responsibility between modules, or adds a layer or a new pattern, draw a coherence map of how the pieces fit together and confirm it with your human before proceeding (Systemic Coherence).
- Draw from the established pattern library rather than inventing — load the conventions skills for the surface you are touching and follow them (No Freelancing). There is exactly one data-access pattern per repository boundary; use the established skill for that surface instead of inventing a second one.

## While writing code

- Follow TDD: every line of production code is justified by a failing test written before it — justification, not coverage percentage, is the goal. Use the `tdd` skill.
- Tests must be sociable; mocks must not be used. Use the `nullables` skill and reference the testing-conventions skills.
- The architecture must stay testable at the unit and integration level — do not write end-to-end browser tests. If a change seems to need one, the design has gone wrong; fix the design.
- When restructuring existing code without changing behavior, use the `refactoring` skill.
- **No Freelancing** — draw from the established library of design patterns rather than inventing. A genuinely new pattern is confirmed with a human and recorded as an ADR before it joins the library.
- **As-Built Documentation** — the documentation describes the system's current behavior from a requirements and design perspective, and any new patterns are reflected accurately in ADRs.

## Before you call it done

- A genuinely new design pattern is confirmed with your human and recorded as an ADR before it is reused (No Freelancing). Do not quietly establish a second way to do something that already has one.
- Once the work is verified, update the as-built documentation to match the current behavior, and confirm any new patterns are reflected accurately in ADRs (As-Built Documentation).

## How this doc relates to the rest

- The skills named above hold the step-by-step procedures; this skill is the index of which standard applies when and which skill carries it. That is "agent docs derive from human docs" in practice — one piece of knowledge, one home.

## Non-Negotiable Constraint

No implementation code is written without a failing test observed first (TDD red phase). No new pattern is introduced without human confirmation and an ADR record (No Freelancing).

## Anti-Rationalization

| Rationalization | Reality |
|---|---|
| "I'll add the ADR later" | The ADR is the gate that allows the pattern to exist at all; it comes before reuse, not after. |
| "This is just a small bolt-on" | Small bolt-ons accumulate into incoherence. Rework to absorb the change cleanly instead. |
| "End-to-end browser tests will catch it" | If a change seems to need an E2E browser test, the unit/integration design has gone wrong; fix the design. |
| "Mocks speed up tests" | Sociable tests without mocks are the standard; mocks are not used. |
