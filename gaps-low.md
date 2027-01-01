# Gap Checklist — LOW (nice-to-have enhancements)

## Rule of Thumb — Scratchpad Changes

Before editing this scratchpad or making any change to openspec-store:

1. **Look at the playground checkout first** — review `.opencode/playground/checkout/repo.yaml` which references the upstream OpenSpec repository at `git@github.com:Fission-AI/OpenSpec.git`.
2. **Validate against the documented OpenSpec spec** — every proposed change must map to a published OpenSpec command, schema field, lifecycle hook, or CLI behavior from the 5 docs (quickstart, stores, customize-schemas, lifecycle-actions, cli).
3. **Change deterministically, never speculatively** — do not guess behavior. If the docs don't describe it, don't implement it. Resolve the reference SHA before proceeding.

---

These items improve the developer experience but are optional. The store can function without them.

## Additional CLI commands

- [x] Add `openspec version` command wrapper — report installed version and optionally check for updates. `bin/openspec` exists in opsx-sample-store-repo but not in openspec-store. **[LOW]**
- [x] Add `openspec install` command wrapper — install standalone openspec. **[LOW]**
- [x] Add `openspec feedback` command wrapper — submit feedback about OpenSpec. **[LOW]**
- [x] Add `openspec completion` command wrapper — install or generate shell completions. **[LOW]**
- [x] Add `openspec update` equivalent — `scripts/sync.sh` syncs upstream skills but doesn't update instruction files like `openspec update` does. **[LOW]**

## Store metadata

- [x] Add `.openspec-store/store.yaml` with `remote` field — canonical clone source recorded in store.yaml. **[LOW]**
- [x] Add registry tracking — docs mention per-machine registry at `~/.local/share/openspec/stores/registry.yaml`. Not tracked in repo. **[LOW]**

## Documentation

- [x] Update `README.md` to reflect store-only structure — currently describes hub-and-spoke control plane, not standard store layout. **[LOW]**
- [x] Update `SETUP.md` to include `openspec store setup` workflow — currently focuses on clone/sync/verify/bump/init-destination/promote. **[LOW]**
- [x] Add `AGENTS.md` section for store-only mode — currently describes control plane + execution plane split. **[LOW]**

## Scripts

- [x] Review `scripts/check-links.sh` usage — currently exists but unclear if referenced by any workflow or command. **[LOW]**
