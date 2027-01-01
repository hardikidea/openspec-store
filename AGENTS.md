# AGENTS.md

openspec-store — control plane. Agent steering grounded in the composio-community/opencode-skills memory-management skill: lightweight memory, high-value context only, incremental updates, deterministic output.

## Memory (read-only, load on demand)

Do not inject memory up front. Load `memory/` files only when an agent (Claude, Codex, OpenCode) needs context for a task.

### How to use while working

**Start of session:** Read `memory/active-context.md` and `memory/tasks.md` to restore context. Never re-explain what's already there.

**During work:** When you make a decision, finish a task, or hit a blocker, update the matching file immediately:
- New decision → `memory/decisions.md`
- Task done / in progress / blocked → `memory/tasks.md`
- Context changed → `memory/active-context.md`

**End of session:** Summarize what changed in `memory/active-context.md` and check off tasks in `memory/tasks.md`. Remove anything stale.

### Archive & reset (after `/opsx-flux-archive`)

When a change is archived:
1. Copy the current `memory/` snapshot to `memory/archive/<change-id>-<date>/`.
2. Reset all `memory/` working files to empty templates (clear objectives, blockers, progress, tasks, decisions).
3. Do not commit archived memory snapshots unless they contain a decision worth keeping.

This keeps memory lightweight for the next change while preserving a record of what was true during this one.

### Files (memory/)
- `active-context.md` — current objectives, blockers, recent progress, pending tasks
- `tasks.md` — task states, updated incrementally
- `decisions.md` — architectural choices, workflow patterns, implementation strategies
- `project-summary.md` — project goals, reusable workflows, recurring preferences

### Rules
1. Keep memory lightweight — simple, structured, easy to review and update.
2. Store high-value context only.
3. Organize structurally — categorized files, no giant unstructured logs.
4. Update incrementally — summarize changes, update task states, remove outdated context; never rewrite everything.
5. Memory must improve execution — reduce repeated explanations, maintain alignment, improve future execution.
6. Review & refine regularly — remove stale context, simplify, merge duplicates.

## Control plane duties

- rules/ — governance (rules/core.md): minimal vertical slices, TDD, mutation testing on design.md targets only, habit-hooks first, no unapproved snoozes, strict budgets (proposal.md < 150 lines, design.md < 250 lines), lazy skill gating, no edits in projected paths.
- skills/ — synced upstream skills at pinned SHAs (manifest.yaml, lock.json).
- specs/ — canonical proposal/spec/design artifacts.
- openspec/schemas/openspec-flux/ — schema + templates.
- scripts/sync.sh — bump upstream SHAs + validate SKILL.md fixtures.
- Determinism: every ref is a full 40-char SHA. No floating refs (branches/tags/HEAD). No artifacts/ directory.
- All changes to rules/skills/schemas originate here, then promote via opsx-sample-store-repo/scripts/promote.sh → PR → merge → re-sync.

### Store-only mode

openspec-store runs in store-only mode: `openspec/config.yaml` declares
`schema: openspec-flux` and `store: openspec-store`. The `lifecycle:` block
defines actions for the six built-in hooks (change.create/apply/archive ×
before/completed) in `auto` or `suggest` mode. The `openspec` CLI (bin/openspec)
provides the documented subcommands (init, new change, validate, archive,
status, show, instructions, doctor, context, store, lifecycle actions, list,
view, templates, preset, config, workset, schemas, schema). Projected paths
(.opencode/rules, .opencode/skills, openspec/schemas/openspec-flux) are read-only
and guarded by .githooks/pre-commit unless OPENSPEC_SYNC=1.
.habit-hooks/snooze.json is {} on main.


## Token discipline

- Write like a person, not an assistant. Cut filler, staging, AI-isms. Be direct.
- No staging ("Here's what you need to know"), no chatbot residue ("Great question!", "As an AI…").
- No forced triads; don't start every sentence with "We."
- No inflated significance words ("pivotal", "game changer", "delve into", "landscape").
- Plain headings, no bold decoration, no emoji, straight quotes only.
- Name the actor; no passive voice. Skip "As you know…"

## Deterministic output

- Pin every ref to a full 40-char SHA (lock.json, manifest.yaml). No branches, tags, HEAD.
- Re-project read-only artifacts from openspec-store@store_ref; CI drift check fails on any diff in projected paths.
- Never edit projected paths in the execution plane. Edit here, promote, merge, re-sync.
- .habit-hooks/snooze.json must be {} on main; snoozes require an approved proposal.md with expiry and owner.

This AGENTS.md complements the workspace-root AGENTS.md writing-style guide; it does not replace it.
