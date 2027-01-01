# Gap Checklist — HIGH (important functionality missing)

## Rule of Thumb — Scratchpad Changes

Before editing this scratchpad or making any change to openspec-store:

1. **Look at the playground checkout first** — review `.opencode/playground/checkout/repo.yaml` which references the upstream OpenSpec repository at `git@github.com:Fission-AI/OpenSpec.git`.
2. **Validate against the documented OpenSpec spec** — every proposed change must map to a published OpenSpec command, schema field, lifecycle hook, or CLI behavior from the 5 docs (quickstart, stores, customize-schemas, lifecycle-actions, cli).
3. **Change deterministically, never speculatively** — do not guess behavior. If the docs don't describe it, don't implement it. Resolve the reference SHA before proceeding.

---

These items significantly degrade the OpenSpec experience. The store may partially work but key workflows are broken or unavailable.

## Schema contract (schema.yaml)

- [x] Rewrite `schema.yaml` to match the docs `artifacts:` contract — current format uses custom `stages:` with `artifact`, `budget_max_lines`, `required_skills`, `optional_skills`, `entry_guard`, `exit_guard`. Docs expect `artifacts:` array with `id`, `generates`, `description`, `template`, `instruction`, `requires` fields per artifact. **[HIGH]**
- [x] Add `instruction` field to each schema artifact — docs require each artifact entry to declare what the agent is told when creating it. Currently missing from all artifacts. **[HIGH]**
- [x] Add `requires` field to each schema artifact — docs require structured dependency declarations (e.g. `tasks` requires `specs` and `design`). Currently uses free-form `entry_guard`/`exit_guard` strings instead. **[HIGH]**
- [x] Add `generates` field to each schema artifact — docs require the filename each artifact produces. Currently missing. **[HIGH]**

## Lifecycle actions

- [x] Add `lifecycle:` block to `openspec/config.yaml` — docs define lifecycle actions under `lifecycle:` with `actions.<id>` containing `title`, `instructions`, and `triggers`. Currently zero matches for `lifecycle:` in any file. **[HIGH]**
- [x] Define lifecycle actions with `title`, `instructions`, and `triggers` — no actions defined anywhere. **[HIGH]**
- [x] Reference the six built-in hooks: `change.create.before`, `change.create.completed`, `change.apply.before`, `change.apply.completed`, `change.archive.before`, `change.archive.completed` — none referenced. **[HIGH]**
- [x] Configure modes: `auto` (run without asking) and `suggest` (offer and wait) — no mode configuration exists. **[HIGH]**
- [x] Add `openspec lifecycle actions` command (and `--at <hook>` filter) — no command or script exists. **[HIGH]**
- [x] Validate lifecycle config — valid hooks, valid modes, no duplicate action names, instructions present — no validation exists. **[HIGH]**

## CLI commands (high-priority missing)

- [x] Add `openspec list` command wrapper — list changes or specs. **[HIGH]**
- [x] Add `openspec view` command wrapper — one-screen dashboard of specs and changes. **[HIGH]**
- [x] Add `openspec templates` command wrapper — resolved template paths for a schema's artifacts. **[HIGH]**
- [x] Add `openspec preset` command wrapper — link presets to a project. **[HIGH]**
- [x] Add `openspec config` command wrapper — view/change global configuration. **[HIGH]**
- [x] Add `openspec workset` command wrapper — compose, keep, and open personal working views. **[HIGH]**

## Git hooks

- [x] Add `.githooks/pre-commit` guard in openspec-store — referenced in `rules/core.md` section 9 and config.yaml `enforced_by`. Currently `.githooks/` directory does not exist. **[HIGH]**
- [x] Pre-commit should block edits to projected paths unless `OPENSPEC_SYNC=1` — currently not implemented. **[HIGH]**

## Habit-hooks

- [x] Create `.habit-hooks/snooze.json = {}` in openspec-store root — docs and rules require snooze.json to be `{}` on main. Currently does not exist in store root. **[HIGH]**

## Store-only mode config

- [x] For destination repos in store-only mode, `openspec/config.yaml` should have `store: openspec-store` — currently not set anywhere in openspec-store. **[HIGH]**
