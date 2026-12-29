---
name: documentation-review
description: Audits documentation for ownership, duplication, code drift, coverage, findability, and audience fit. Use when a user asks for a documentation review, or wants docs checked for drift duplication, or single-source-of-truth.
argument-hint: "[scope]"
---

# Documentation Review

STARTER_CHARACTER = 🗂

## Principles

Read `ai-tooling-doc-conventions`. This skill's job is to review docs against that stance.

## Step 1 — Establish the review scope

Identify the scope before reading anything; never default to "the whole repo". If it is unclear what the user wants reviewed then ask them.

State the resolved scope in one line before reviewing.

## Step 2 — Inventory the docs

Build the map before judging. List the human-facing docs in scope and the agent files that overlap them:

- **Human docs**: the locations `ai-tooling-doc-conventions` lists as human-owned, narrowed to the scope.
- **Agent files**: the locations `ai-tooling-doc-conventions` lists as agent-owned, narrowed to the scope.
- **The code being described**: the source the docs claim to explain — you need it open to check accuracy in Step 3.

For each human doc, note its **intended audience and type** (see the Diátaxis lens in Step 4) and whether anything links
_to_ it. A doc nobody links to is a findability problem even if its content is perfect.

## Step 3 — Mechanical drift checks (cheap, objective, do first)

Validate:

1. **Cited paths resolve.** For every `path/to/file.ts` or `path:line` a doc references, confirm the file exists, the
   line exists, and the reference says what the code says.
2. **Commands are real.** Scripts and flags a doc tells a human to run (npm scripts) should exist and accept the documented flags. Cross-check against `package.json`.
3. **Symbols still exist.** Flag names (`marketplaceEnableAiWipEndpointOverride`), env vars, exported types/functions,
   table/column names a doc names — confirm they're still in the code. Renamed-but-not-in-docs is classic drift.
4. **Diagrams match structure.** If an architecture/workflow diagram lists components or a request flow, sanity-check
   it against the current directory layout — deleted/renamed components are stale.

Record each drift hit with the doc location and the contradicting code location — these populate the report's
highest-priority bucket.

## Step 4 — Evaluate against the rubric

Walk the in-scope docs against the five lenses below. Lens 1 is the most important — spend the most effort there.

### Lens 1 — Single source of truth (the documentation ledger)

For each **material claim** in scope classify it:

- ✅ **Canonical + referenced** — lives in one human doc, and the agent files point at it. No fix; note it so a later pass doesn't "helpfully" duplicate it.
- ⚠️ **Agent-file-only** — a human would want this, but it lives only in an agent file or a skill. **Promote** it into the right human doc and leave a pointer behind.
- ⚠️ **Unreferenced** — lives in a human doc, but the agent file that needs it doesn't point there. **Add a pointer** so the agent reads from the source of truth.
- ❌ **Duplicated** — the same claim is written in two or more places, doc↔doc or doc↔agent-file. **Collapse** it: pick the canonical human doc, replace the others with pointers.

When you recommend a canonical home, name it; don't just say "consolidate."

### Lens 2 — Coverage

Is each thing a reader needs documented _somewhere a human would look_? Check, scoped:

- Every subsystem / package has an entry doc (a `readme.md`) that orients a newcomer.
- Public/exported surfaces, operational procedures (deploy, migrate, roll back, recover), and **non-obvious
  decisions** (the _why_, not the _what_) are written down.
- Gaps that bit someone recently (if reviewing a diff: did new behavior, a new flag, or a new procedure ship without a
  doc?).

Don't demand docs for the self-evident. Coverage means _the non-obvious is captured_, not _everything is narrated_.

### Lens 3 — Findability & linkage

Can a reader reach each doc from an entry point? Trace: root `readme.md` → subsystem `readme.md` → detail doc. Flag
orphan docs (exist, nothing links to them) and missing indexes (a `docs/` folder with no map). Agent-file pointers (Lens 1) are part of findability for the Claude reader specifically.

### Lens 4 — Accuracy & freshness

Does the prose still describe how the system actually behaves?

### Lens 5 — Audience fit & altitude (Diátaxis lens)

Right _type_ of doc for the need — keep the four kinds from bleeding into each other:

- **Tutorial** (learning-oriented, "get started")
- **How-to** (task-oriented, "deploy the image")
- **Reference** (information-oriented, "every flag and its meaning")
- **Explanation** (understanding-oriented, "why the assistant is split into `assistant/` and `assistant-wip/`").

A how-to padded with rationale, or a reference that assumes tutorial context, is an altitude problem — flag it and say
which type it should be. Also flag over-documentation: prose that restates self-evident code, or a 300-line doc for a
30-line concept.

## Step 5 — Hand back

Prioritize and summarize your findings, and report back to the user for guidance on how to proceed. **Do not start
editing docs**.
