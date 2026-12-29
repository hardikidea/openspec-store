---
name: review-code
description: Reviews a diff against a base ref using repo conventions, producing a report without edits or commits. Use when a user requests a review on a branch, diff, PR, etc.
---

### 1. Establish the review scope (base ref + HEAD)

Whatever the user said is the fixed point — a commit SHA, branch name, tag, `main`, `HEAD~5`, etc. If they didn't
specify one, ask for it.

Capture the diff command once: `git diff <fixed-point>...HEAD` (three-dot, so the comparison is against the merge-base).
Also note the list of commits via `git log <fixed-point>..HEAD --oneline`.

Before going further, confirm the fixed point resolves (`git rev-parse <fixed-point>`) and the diff is non-empty. A bad
ref or empty diff should fail here — not inside two parallel sub-agents.

State the resolved scope in one line before reviewing: _"changes on `<branch>` since `<base-ref>`"_.

### 2. Gather intent (optional, when it exists)

A review is sharper when it checks intent, not just mechanics. Pull in whatever context exists — skip cleanly when it
doesn't:

Look for the originating plan/spec, in this order:

1. A path the user passed as an argument.
2. Fetched via the workflow in `docs/agents/planning-workspaces.md`.
3. If nothing is found, ask the user where the spec is. If they say there isn't one, review on conventions + the diff
   alone — the intent-coverage axis just drops out. Don't manufacture a plan that isn't there.

### 3. Identify the standards sources

Match the changes to the standards (`CONTRIBUTING.md`/skills) and load them. 

On top of whatever the repo documents, the Code Quality axis always carries a `lens` pass. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag,
  suppress the `lens` finding.
- **Always a judgement call.** Each lens is a labeled heuristic ("possible Feature Envy"), never a hard violation — and,
  like any standard here, skip anything tooling already enforces.

All the lenses to run are under `references/lenses`.

### 4. Spawn review sub-agents in parallel

**Code Quality sub-agent prompt** — include:

- The full diff command and commit list.
- The list of standards-sources files you found in step 3
- The brief: "Report - (a) every place the diff violates a documented standard: cite the governing standard (file + the
  rule); and (b) any baseline lens finding you spot: name it and quote the chunk. Distinguish hard violations from
  judgement calls — documented-standard breaches can be hard, but baseline lens findings are always judgement calls, and
  a documented repo standard overrides the baseline. Skip anything tooling enforces. Severity should be either high,
  medium, low or judgment-call. Order findings by severity, highest first. Under 1000 words. If the cap forces you to
  omit findings, end with `Omitted: N (severities: …)`."
- Template for each line item result:
  `** - <file:linenumber where relevant>** : <severity>: <governing standard or lens>. <description of issue/violation>`

**Spec/Plan/Intent sub-agent prompt** — include:

- The diff command and commit list.
- The path or fetched contents of the spec/plans.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that
  wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote
  the spec line for each finding. Order findings by impact, highest first. Under 600 words. If the cap forces you to
  omit findings, end with `Omitted: N (by category: a/b/c)`."

If the spec is missing, skip the Spec sub-agent and note this in the final report.

### 5. Aggregate

Present the reports under `## Spec/Plan/Intent` and `## Code Quality` headings, verbatim or lightly cleaned. Do **not**
merge or rerank findings between the two sections.

End with a one-line summary: total findings per axis, and the worst issue _within each axis_ (if any). Don't pick a
single winner across axes — that's the reranking the separation exists to prevent.
