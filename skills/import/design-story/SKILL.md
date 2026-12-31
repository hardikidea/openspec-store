---
name: design-story
description: Use when creating a design for a story, covering technical requirements, data, auth, observability, and rollback.
license: MIT
---

# Design Story

## Workflow

Follow these steps in order to produce a grounded story design.

## Step 1: Ensure Technical Requirements are understood

Question the user only for what is actually unanswered. If the user already supplied an answer or if the answer is
already defined clearly in the context documents referenced in earlier planning stages, rely on that information; where
ambiguous, state your assumptions for the user to confirm.

### Feature flag

1. **Feature flag**: ensure understanding of whether the story is released behind a feature flag and/or keystoned and
   the conventions for doing so.

### Data & integrations

2. **Persistence**: new tables/columns? Migrations needed?
3. **External integrations**: AI/LLM, AWS services, OpenSearch, third-party APIs?
4. **Auth**: does the endpoint require authentication or authorization?

### Context the user already has

5. **Existing files/patterns** the user expects this to follow or extend — links to similar code are gold.
6. **Known constraints**: performance budgets, deadline, compliance, ongoing work that might conflict.

### Operations

7. **Observability & alerting**: what signal tells you this is working in prod, and does any failure mode need a new
   alert?
8. **Rollback**: if this misbehaves in prod, how is it backed out — flag off, revert, or roll-forward migration?
9. **Deploy order**: one integration deploys the backend before the frontend (`.github/workflows/deploy.yml`). If the
   change needs another order, such as the frontend live before the backend drops a field it requires, the Migration
   Plan names separate integrations, and the tasks mark each boundary with a deploy gate.

## Step 2: Survey the codebase for grounding context

Once the user answers, survey the existing code so the plan cites real files (not invented ones). At minimum:

- Identify the closest existing exemplar (e.g. "this endpoint follows `endpoints/health/health_controller.ts`").
- Identify which skills, or package `CONTRIBUTING.md`, will govern each task and cite them in the plan's "Conventions invoked" list.
- Find the actual feature-flag wiring point if one is being introduced.
- Confirm naming/conventions in adjacent code, so the plan recommends consistent names.

**Cite file paths with `path:line` when referencing specific code.** Future-you needs to be able to jump to it.

**Open the real files you cite, don't just grep them.** Reading a file on disk auto-attaches its convention skill
(they're path-scoped), so the survey is grounded in the live conventions — the exemplar, the twin, and adjacent code
pull theirs in for free. For a surface this work will _create_, no file exists yet to trigger on (and a path-scoped
skill can't be reliably loaded by name), so the "Conventions invoked" citation is the durable fallback.

## Step 2.5: Twin-and-first audit (make the plan easy)

Two failure modes recur and survive code review because reviewers see the diff, not the pair:

- **Parallel-system blindness.** A new file is built by analogy to an existing twin — same role, similar shape, often a
  sibling in the same directory. The analogy lives in the author's head; the duplication ships because reviewers see
  only the new file's diff, not the pair.
- **First-of-its-kind blindness.** The task is the first place in the codebase to do `<X>` — a new request/response
  shape, a new outbound integration, a new auth or error variant. No helper exists, so the task solves it inline. The
  next task does the same. Two copies land before anyone notices.

This audit catches both at the **plan grain** — the same "make the change easy, then make the easy change" principle the
TDD loop applies at the test grain. Prep work goes in front as its own task, not woven into an unrelated task.

### Twin audit

For each task that introduces a class, module, or file, identify its **closest existing analogue**. Look for:

- Same directory + similar name suffix — one file looks like a prefixed or qualified variant of an existing one.
- A `wip_<X>` or `<variant>_<X>` next to `<X>` from a feature-flag promotion or variant pattern.
- The same role in a different feature (e.g. one controller alongside another controller serving an analogous purpose).

If a twin exists, the plan must include **one of**:

- A prep task (usually 0.X) to extract shared structure from the twin _before_ the new file is built. Preferred when the
  duplication will be obvious — both files would re-implement the same error handling, the same option-defaulting, the
  same boilerplate around a common operation.
- A deferral note in **Design decisions** with the reason ("we don't know the third use case yet", "twin is in flux").

Silence is not an option. If you didn't audit, the duplication will land.

### First-instance audit

For each task, ask: does any line introduce a pattern that **doesn't yet exist in the codebase**? Concrete trigger
categories:

- Reading a request body in a format the codebase doesn't already parse.
- Returning a response in a content type the codebase doesn't already emit.
- A new outbound HTTP shape (auth header, retry policy, signing scheme).
- A new auth realm, token type, or credential source.
- A new error response shape.
- A new test category (e.g. integration vs. unit, LLM tests) without an existing exemplar.

If a trigger fires, the plan must include **one of**:

- A prep task to build the helper _now_, with the first consumer as its driving test (preferred — even at one consumer,
  the helper's existence prevents the next inline copy).
- A deferral note with the reason ("inline for now; second use case unclear", "helper shape would be guessed",
  "literally two lines").

### Make the change easy

Run the `make-the-change-easy` skill.

### Recording the audit

Under **Codebase context** in the plan, record the result — even when both audits are clean. Silence reads as "didn't
look."

## Step 2.6: Decide vs. ask — surface consequential forks before writing

Step 1 asked the _requirement_ questions up front. The survey (Step 2) and audit (Step 2.5) routinely surface a
different kind of question: a **design fork** — two or more viable ways to build something, visible only once you'd seen
the code. **These are not automatically yours to settle.** Before writing the plan, sort every fork into
_decide-and-document_ or _ask-the-human_, and surface the latter via `AskUserQuestion` (one batched round — the same
gate as Step 1, later in the flow; a second questioning round here is expected, not a failure of Step 1).

**Ask the human when the fork is consequential — _even if one option looks obviously correct_:**

- It's a **security / trust / auth-realm** choice (e.g. self-validate a new credential inside this endpoint vs. extend
  the shared authenticator; where the trust boundary lives).
- It's **costly or hard to reverse** — a persisted data shape, a public/response contract, or **a new parallel system
  vs. extending a shared one**.
- It **touches a boundary other code depends on** (blast radius beyond this feature).
- There are **genuinely multiple viable approaches** and the spec/conventions don't pick one.

**Decide and document (no need to ask) when** the fork is low-stakes, local to this feature, reversible, and follows an
established convention or default — "put the new method on the existing repo," a frontend formatting rule, a name.
Over-asking trains the human to rubber-stamp; reserve the ask for forks that actually move the architecture.

**The rationalization that defeats this gate** (and is the reason it exists): _"the spec/convention makes one option
obviously correct, so I don't need to ask."_ The spec deciding the **mechanism** (which credential, which algorithm,
which table) does **not** decide the **architectural locus** — whether the new logic lives in a parallel realm or
extends a shared boundary, where the seam goes, what other code it touches. When the still-open remainder is
consequential by the tests above, **ask, and lead with your recommendation as the first option.** A confident
recommendation is a reason to _present_ the choice, not skip it. Writing the rejected path under "Design decisions
(alternative considered: … rejected because …)" is **not** a substitute for letting the human choose a consequential
fork — a buried "alternative considered" line is not consent.
