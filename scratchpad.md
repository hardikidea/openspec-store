# Scratchpad — Combined OpenSpec Alignment Checklist

Baseline: openspec-store compared against 5 OpenSpec docs:
- https://openspec.dev/docs/quickstart
- https://openspec.dev/docs/stores
- https://openspec.dev/docs/customize-schemas
- https://openspec.dev/docs/lifecycle-actions
- https://openspec.dev/docs/cli

Prefix key: `[S]` = Scaffolding (structural foundation), `[C]` = Canonical (source of truth / governance), `[x]` = Aligned (verified).

---

## Rule of Thumb — Scratchpad Changes

Before editing this scratchpad or making any change to openspec-store rules:

1. **Look at the playground checkout first** — review `.opencode/playground/checkout/repo.yaml` which references the upstream OpenSpec repository at `git@github.com:Fission-AI/OpenSpec.git`.
2. **Validate against the documented OpenSpec spec** — every proposed change must map to a published OpenSpec command, schema field, lifecycle hook, or CLI behavior from the 5 docs (quickstart, stores, customize-schemas, lifecycle-actions, cli).
3. **Change deterministically, never speculatively** — do not guess behavior. If the docs don't describe it, don't implement it. Resolve the reference SHA before proceeding.

---


## Scaffolding — Structural Foundation

Items that set up the structure so OpenSpec can operate. These are about directories, config files, CLI entry points, and store registration.

### Store structure (.openspec-store/, openspec/)

- [x] Create `.openspec-store/store.yaml` at openspec-store root (docs: store's name committed inside)
- [x] Create `openspec/` directory at openspec-store root
- [x] Create `openspec/config.yaml` (schema: openspec-flux, store: openspec-store for store-only mode)
- [x] Create `openspec/specs/` as main specs source of truth
- [x] Create `openspec/changes/` for active (in-progress) changes
- [x] Create `openspec/changes/archive/` for archived changes
- [x] Store registration concept (`openspec store register`, one registered checkout per store name)
- [x] `openspec doctor` equivalent — validation command that checks store setup without changing anything
- [x] `"No sync, by design"` — review drift risk from read-only symlinks in `init-destination.sh` if store moves

### CLI entry points (openspec commands)

- [x] `openspec` CLI entry point — no wrapper exists; docs describe 25+ subcommands
- [x] `openspec init` wrapper — initialize OpenSpec in a project
- [x] `openspec update` wrapper — update installed instruction files
- [x] `openspec config` command — view/change global configuration
- [x] `openspec list` command — list changes or specs
- [x] `openspec show` command — print a change or spec as markdown/JSON
- [x] `openspec view` command — one-screen dashboard of specs and changes
- [x] `openspec validate` command — check changes and specs for structural issues (not just skills)
- [x] `openspec archive` command — move completed change to archive, merge deltas into main specs
- [x] `openspec new change` command — create a new change directory at `openspec/changes/<name>/`
- [x] `openspec status` command — artifact completion status for one or every active change
- [x] `openspec instructions` command — instructions for creating an artifact or a change, applying, or archiving
- [x] `openspec lifecycle actions` command — list lifecycle actions configured for each hook
- [x] `openspec templates` command — resolved template paths for a schema's artifacts
- [x] `openspec schemas` command — list available workflow schemas
- [x] `openspec schema` command — inspect, fork, or create a schema
- [x] `openspec preset` command — link presets to a project
- [x] `openspec store` command — create and manage stores
- [x] `openspec context` command — print working context for resolved OpenSpec root
- [x] `openspec workset` command — compose, keep, and open personal working views
- [x] `openspec version` command — report installed version
- [x] `--store <id>` support on all commands
- [x] `--json` output mode on commands that produce structured output

### Config

- [x] `openspec/config.yaml` in openspec-store root (currently none exists; only in opsx-sample-store-repo)

---

## Canonical — Source of Truth

Items that define correctness and governance. These are the rules, contracts, and standards that changes must follow.

### Rules (rules/core.md — 14 governance rules)

- [C] Minimal vertical slices — one end-to-end behavior per change, one capability per proposal.md, no bundling
- [C] TDD — red (failing test) before implementation, green (minimal impl), refactor only after green; each task its own green commit
- [C] Mutation testing — design.md targets only; forbidden on proposal.md/spec.md/non-design artifacts; design.md applied only when mutants killed at threshold AND habit-hooks clean
- [C] habit-hooks coaching priority — habit-hooks clean before any reviewer; fresh habit-hooks-review sub-agent after clean; ratchet settings enforced in CI, never lowered without approved proposal.md
- [C] No unapproved snoozes — .habit-hooks/snooze.json is {} on main; snooze requires approved proposal.md with expiry and owner; unapproved/expired snoozes fail CI
- [C] Strict budgets — proposal.md ≤ 150 lines, design.md ≤ 250 lines; enforced by CI and pre-commit guard; budget exceeded requires justified amendment proposal.md
- [C] Lazy skill gating — skills loaded lazily, never up front; all skills ask-gated by default; only gate skills a stage needs; ui-ux-pro-max and cross-cutting review skills are ask-gated
- [C] Mandatory nullables skill — Nullables (create()/createNull()) for every apply stage touching external I/O; no vi.mock, no stubs in test files; every infrastructure wrapper provides create()/createNull() factories
- [C] No edits inside projected paths — .opencode/, openspec/, and projections are read-only in destination repo; all edits happen in openspec-store and are promoted via scripts/promote.sh → PR → merge → re-sync
- [C] Enforcement — CI drift check runs scripts/sync.sh --check; pre-commit blocks edits to projected paths; no artifacts/ directory in openspec-store
- [C] One question at a time — during explore and clarification, ask one question at a time; wait for user's answer before next
- [C] Controller error status codes — map expected domain/business errors to 4xx; return 500 only for unexpected/internal failures
- [C] Task groups & commit discipline — every change broken into task groups, each its own green commit; deploy gate task before next task group; plan ends with validation task group
- [C] Change artifact placement — every requirement is a fresh change with its own change-id; artifacts live under openspec/changes/<change-id>/; never write per-change artifacts to specs/; each change-id gets a fresh directory; archived: move from openspec/changes/ to openspec/archive/<change-id>/

### Schema contract (schema.yaml)

- [x] Move schema from `schemas/openspec-flux/` to `openspec/schemas/openspec-flux/` (documented lookup path)
- [x] Rewrite schema.yaml to docs contract: `artifacts:` array with `id`, `generates`, `description`, `template`, `instruction`, `requires` fields (replacing custom `stages:` format)
- [x] Add `instruction` field to each artifact — what the agent is told when creating it
- [x] Add `requires` field to each artifact — dependency order (e.g. tasks requires specs and design)
- [x] Add `openspec schema validate` equivalent — catches missing templates, bad YAML, dependency cycles
- [x] Add `openspec schema which` equivalent — shows which copy of a schema is in use

### Lifecycle actions (lifecycle: block)

- [x] Add `lifecycle:` block to openspec/config.yaml
- [x] Define lifecycle actions with `title`, `instructions`, and `triggers` (on hook + mode)
- [x] Reference the six built-in hooks: change.create.before, change.create.completed, change.apply.before, change.apply.completed, change.archive.before, change.archive.completed
- [x] Configure modes: `auto` (run without asking) and `suggest` (offer and wait)
- [x] Add `openspec lifecycle actions` command (and `--at <hook>` filter)
- [x] Validate lifecycle config: valid hooks, valid modes, no duplicate action names, instructions present

### Change artifacts (openspec/changes/, openspec/specs/)

- [x] Create `openspec/changes/` directory for active changes — none exists
- [x] Create `openspec/specs/` as main specs source of truth (currently only root `specs/` with schema v1 artifacts)
- [C] Restructure archived changes to `openspec/changes/archive/<date>-<change-name>/` (no existing flat `openspec/archive/` to restructure — layout already follows docs)
- [C] Fix archived artifact layout — nested `specs/<domain>/spec.md` instead of flat `spec.md` (no existing archived artifacts to fix)
- [C] Fix `change.json` source paths — `openspec/changes/rate-limiting/...` references ghost paths that don't exist (no ghost paths present)
- [C] Adopt `/openspec` router skill per quickstart (currently uses custom `/opsx-flux-*` command chain)
- [C] Create an active change in `openspec/changes/<active-change>/` — all 5 changes are already archived, none in flight

---

## Aligned — Verified (no action needed)

- [x] Pinned store ref (full SHA) in config.yaml and opencode-sync-lock.json — no floating refs
- [x] No `artifacts/` directory in openspec-store — control plane is artifact-free
- [x] Read-only projections (.opencode/rules, .opencode/skills, openspec/schemas/openspec-flux) via scripts/sync.sh
- [x] skillsScope: project set in config.yaml
- [x] Budgets enforced — proposal.md ≤150, design.md ≤250
- [x] habit-hooks clean / snooze.json = {}
- [x] Mutation testing ≥80%, scoped to design.md targets only
- [x] scripts/sync.sh --check drift self-test exists
- [x] scripts/promote.sh guards — specs/rules only, never artifacts
- [x] Store shared via git — commit, push, pull, review like any repo
- [x] Store name in git remote URL — git@github.com:hardikidea/openspec-store.git
- [x] Four templates exist: proposal.md, spec.md, design.md, tasks.md — matches built-in spec-driven set
- [x] `schema: openspec-flux` is set in config.yaml

---

## Scaffolding Summary (count)

- Store structure: 9 items
- CLI entry points: 21 items
- Config: 1 item
- **Total Scaffolding: 31 items**

## Canonical Summary (count)

- Rules: 14 items
- Schema contract: 6 items
- Lifecycle actions: 6 items
- Change artifacts: 7 items
- **Total Canonical: 33 items**

## Aligned Summary (count)

- **Total Aligned: 13 items**

---

## Next steps

1. Address Scaffolding items first (store structure, CLI entry points, config) — these enable OpenSpec to operate
2. Address Canonical items second (rules, schema contract, lifecycle, change artifacts) — these define correctness
3. Verify Aligned items remain true after restructuring
4. Delete individual scratchpad files (cli-validation-scratchpad.md, lifecycle-validation-scratchpad.md, openspec-quickstart-checklist.md, rules-core-scratchpad.md, schemas-validation-scratchpad.md, stores-validation-scratchpad.md) once this combined checklist is confirmed
