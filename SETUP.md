# ⚙️ Setup — openspec-store (Control Plane)

Pinned SHAs, no floating refs. All rule/skill/schema changes originate here.

---

## 📊 Stats

| Step | Command |
| ---- | ------- |
| 1️⃣ Clone | `git clone ... && cd openspec-store` |
| 2️⃣ Store setup | `./bin/openspec store setup` (creates .openspec-store/store.yaml + openspec/config.yaml) |
| 3️⃣ Sync skills | `bash scripts/sync.sh` |
| 4️⃣ Verify | `bash scripts/sync.sh --check` |
| 5️⃣ Bump skill | `bash scripts/sync.sh --bump <skill-name>` |
| 6️⃣ Init destination | `bash scripts/init-destination.sh <dest> [sha]` |
| 7️⃣ Promote | `./scripts/promote.sh --from specs/spec.md --change-id <id>` |

![Steps](https://img.shields.io/badge/setup-7%20steps-blue)
![Prereqs](https://img.shields.io/badge/prereqs-4-green)

---

## 📋 Prerequisites

- `git`
- `python3`
- `jq`
- `npm` / `node` >= 20 (for sync script validation)

---

## 1️⃣ Clone

```bash
git clone git@github.com:hardikidea/openspec-store.git
cd openspec-store
```

## 2️⃣ Sync upstream skills at pinned SHAs

```bash
bash scripts/sync.sh
```

Copies each skill from `lock.json` into `skills/<name>/`, strips `.git`,
validates SKILL.md frontmatter and relative links.

## 3️⃣ Verify (CI drift self-test)

```bash
bash scripts/sync.sh --check
```

Exits non-zero on invalid SKILL.md fixtures, broken relative links, or
non-idempotent output.

## 4️⃣ Bump a skill to latest upstream HEAD

```bash
bash scripts/sync.sh --bump <skill-name>
```

Rewrites `manifest.yaml` and `lock.json` with the new 40-char SHA, then
re-syncs that skill.

## 5️⃣ Initialize a destination repo

```bash
bash scripts/init-destination.sh <dest-repo-path> [store-ref-sha]
```

Re-projects read-only artifacts (`rules/`, `skills/`, `openspec/schemas/openspec-flux/`),
copies commands, installs the pre-commit guard, and installs dependencies.

## 6️⃣ Promote a change (execution plane → control plane)

From the destination repo:

```bash
./scripts/promote.sh --from specs/spec.md --change-id <id>
```

Copies only `specs/` or `rules/` deltas (never `artifacts/`) to a
`promote/<id>` branch in `openspec-store`. Open a PR from that branch into
`main`, merge, then re-sync the destination.

---

## 🔒 Integrity rules

- Every ref is a full 40-char SHA. No branches, tags, or HEAD.
- No `artifacts/` directory in this control plane.
- `.opencode/`, `openspec/`, and projected paths are read-only in the destination; edit here and promote.

---
