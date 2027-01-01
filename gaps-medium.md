# Gap Checklist — MEDIUM (workflow degradation)

## Rule of Thumb — Scratchpad Changes

Before editing this scratchpad or making any change to openspec-store:

1. **Look at the playground checkout first** — review `.opencode/playground/checkout/repo.yaml` which references the upstream OpenSpec repository at `git@github.com:Fission-AI/OpenSpec.git`.
2. **Validate against the documented OpenSpec spec** — every proposed change must map to a published OpenSpec command, schema field, lifecycle hook, or CLI behavior from the 5 docs (quickstart, stores, customize-schemas, lifecycle-actions, cli).
3. **Change deterministically, never speculatively** — do not guess behavior. If the docs don't describe it, don't implement it. Resolve the reference SHA before proceeding.

---

These items degrade workflow quality but are not blocking. The store can operate but with reduced developer experience.

## CLI output modes

- [x] Add `--store <id>` support to all commands — docs specify every command takes `--store <id>` to use a registered store as the OpenSpec root. Currently not implemented. **[MEDIUM]**
- [x] Add `--json` output mode to commands that produce structured output — docs specify `--json` flag on list, show, validate, archive, new, status, instructions, lifecycle actions, templates, schemas, schema, store, doctor, context, version. Currently not implemented. **[MEDIUM]**
- [x] Add `--no-interactive` flag support — docs specify this for non-interactive terminal use. Not implemented. **[MEDIUM]**

## Scripts

- [x] Create `scripts/lifecycle-actions.sh` — reads `lifecycle:` block from config.yaml, lists actions without executing, supports `--at <hook>`. Currently does not exist. **[MEDIUM]**
- [x] Create `scripts/openspec-validate.sh` — validates changes and specs for structural issues (delta specs, task checkboxes, archive merge preflight, lifecycle config). Currently `scripts/sync.sh --check` only validates skills. **[MEDIUM]**
- [x] Create `scripts/openspec-doctor.sh` — checks registration, metadata, and Git state for registered stores. Currently does not exist. **[MEDIUM]**
- [x] Create `scripts/openspec-context.sh` — prints working context for resolved OpenSpec root. Currently does not exist. **[MEDIUM]**

## CI / drift check

- [x] Add drift-check CI specifically for store structure — current `.github/workflows/drift-check.yml` exists but should verify `.openspec-store/store.yaml`, `openspec/`, `openspec/config.yaml`, `openspec/schemas/openspec-flux/` integrity. **[MEDIUM]**
- [x] Add `openspec validate --all --strict` to CI drift check — validates all changes and specs plus lifecycle: block in config.yaml. **[MEDIUM]**

## Skills / rules alignment

- [x] Ensure `scripts/sync.sh --check` also validates schema.yaml structure (not just SKILL.md frontmatter) — currently only validates skills. **[MEDIUM]**
- [x] Ensure `scripts/promote.sh` guards also cover lifecycle: block changes — currently only guards specs/rules. **[MEDIUM]**
