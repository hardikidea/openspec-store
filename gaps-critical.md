# Gap Checklist — CRITICAL (store cannot function as an OpenSpec store)

## Rule of Thumb — Scratchpad Changes

Before editing this scratchpad or making any change to openspec-store:

1. **Look at the playground checkout first** — review `.opencode/playground/checkout/repo.yaml` which references the upstream OpenSpec repository at `git@github.com:Fission-AI/OpenSpec.git`.
2. **Validate against the documented OpenSpec spec** — every proposed change must map to a published OpenSpec command, schema field, lifecycle hook, or CLI behavior from the 5 docs (quickstart, stores, customize-schemas, lifecycle-actions, cli).
3. **Change deterministically, never speculatively** — do not guess behavior. If the docs don't describe it, don't implement it. Resolve the reference SHA before proceeding.

---

These items block the store from being a valid OpenSpec store per the docs. Without them, CLI commands like `openspec new change`, `openspec validate`, `openspec archive`, `openspec status`, `openspec store setup`, `openspec store register`, etc. will not work.

## Store structure (missing entirely)

- [x] Create `.openspec-store/store.yaml` at openspec-store root — docs require this as the store's identity file. `openspec store setup` and `openspec store register` both expect it. Contains: `name`, `remote`. **[CRITICAL]**
- [x] Create `openspec/` directory at openspec-store root — docs show this as the standard store layout containing config.yaml, specs/, changes/, changes/archive/. **[CRITICAL]**
- [x] Create `openspec/config.yaml` — required by docs. Declares `schema: openspec-flux`, `store: openspec-store` (for store-only mode), and other settings. Currently none exists in openspec-store (only in opsx-sample-store-repo). **[CRITICAL]**
- [x] Create `openspec/specs/` — main specs source of truth per docs. **[CRITICAL]**
- [x] Create `openspec/changes/` — active (in-progress) changes directory per docs. **[CRITICAL]**
- [x] Create `openspec/changes/archive/` — archived changes directory per docs. **[CRITICAL]**

## CLI entry points (missing entirely)

- [x] Add `openspec` CLI entry point — none of the 25+ documented subcommands exist in openspec-store. No `bin/openspec`, no `scripts/openspec-*.sh` wrappers. **[CRITICAL]**
- [x] Add `openspec init` command wrapper — initialize OpenSpec in a project. **[CRITICAL]**
- [x] Add `openspec new change` command wrapper — create a new change directory at `openspec/changes/<name>/`. **[CRITICAL]**
- [x] Add `openspec validate` command wrapper — check changes and specs for structural issues (currently only `scripts/sync.sh --check` validates skills, not changes/specs). **[CRITICAL]**
- [x] Add `openspec archive` command wrapper — move completed change to archive and merge deltas into main specs. **[CRITICAL]**
- [x] Add `openspec status` command wrapper — artifact completion status for active changes. **[CRITICAL]**
- [x] Add `openspec show` command wrapper — print a change or spec as markdown/JSON. **[CRITICAL]**
- [x] Add `openspec instructions` command wrapper — instructions for creating artifacts, applying, archiving. **[CRITICAL]**
- [x] Add `openspec doctor` command wrapper — report relationship health for resolved OpenSpec root. **[CRITICAL]**
- [x] Add `openspec context` command wrapper — print working context for resolved OpenSpec root. **[CRITICAL]**
- [x] Add `openspec store` command wrapper — create and manage stores (setup, register, list, doctor, bind, unbind, remove). **[CRITICAL]**
- [x] Add `openspec schemas` / `openspec schema` command wrapper — list and inspect schemas. **[CRITICAL]**

## Schema location

- [x] Move schema from `schemas/openspec-flux/` to `openspec/schemas/openspec-flux/` — docs define project schema lookup path as `openspec/schemas/<name>/`. Current location (`schemas/openspec-flux/` at root) is not discoverable by `openspec schema which openspec-flux`. **[CRITICAL]**
