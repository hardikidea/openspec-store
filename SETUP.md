# Setup — openspec-store (Control Plane)

Pinned SHAs, no floating refs. All rule/skill/schema changes originate here.

## Prerequisites

- `git`
- `python3`
- `jq`
- `npm` / `node` >= 20 (for sync script validation)

## 1. Clone

```bash
git clone git@github.com:hardikidea/openspec-store.git
cd openspec-store
```

## 2. Sync upstream skills at pinned SHAs

```bash
bash scripts/sync.sh
```

Copies each skill from `lock.json` into `skills/<name>/`, strips `.git`, validates SKILL.md frontmatter and relative links.

## 3. Verify (CI drift self-test)

```bash
bash scripts/sync.sh --check
```

Exits non-zero on invalid SKILL.md fixtures, broken relative links, or non-idempotent output.

## 4. Bump a skill to latest upstream HEAD

```bash
bash scripts/sync.sh --bump <skill-name>
```

Rewrites `manifest.yaml` and `lock.json` with the new 40-char SHA, then re-syncs that skill.

## 5. Initialize a destination repo

```bash
bash scripts/init-destination.sh <dest-repo-path> [store-ref-sha]
```

Re-projects read-only artifacts (`rules/`, `skills/`, `schemas/openspec-flux/`), copies commands, installs the pre-commit guard, and installs dependencies.

## 6. Promote a change (execution plane → control plane)

From the destination repo:

```bash
./scripts/promote.sh --from specs/spec.md --change-id <id>
```

Copies only `specs/` or `rules/` deltas (never `artifacts/`) to a `promote/<id>` branch in `openspec-store`. Open a PR from that branch into `main`, merge, then re-sync the destination.

## Integrity rules

- Every ref is a full 40-char SHA. No branches, tags, or HEAD.
- No `artifacts/` directory in this control plane.
- `.opencode/`, `openspec/`, and projected paths are read-only in the destination; edit here and promote.
