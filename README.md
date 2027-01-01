# 🚀 openspec-store — Control Plane

Canonical control plane for the hub-and-spoke OpenSpec workspace. This repo holds
the rules, synced upstream skills, canonical specs, the OpenSpec schema, and the
sync/promotion scripts. The execution plane (`app-repo`) projects `rules/`,
`skills/`, and `openspec/schemas/openspec-flux/` from here as read-only.

---

## 📊 Stats

| Metric | Value |
| ------ | ----- |
| 🧩 Pinned upstream skills | 7 |
| 📜 Governance rules files | 1 |
| 📄 Canonical spec artifacts | 4 |
| 🔧 Schema stages | 4 |
| 🔒 Full-SHA lock entries | 7 |

![Pinned skills](https://img.shields.io/badge/skills-7-blue)
![Specs](https://img.shields.io/badge/specs-4-blue)
![Rules](https://img.shields.io/badge/rules-1-blue)
![Lock file](https://img.shields.io/badge/lock-full%20SHA-green)

---

## 📂 Layout

```
openspec-store/
├── .openspec-store/          # store identity (store.yaml)
├── bin/openspec              # OpenSpec CLI entry point
├── openspec/                 # OpenSpec store config (store-only mode)
│   ├── config.yaml           # schema: openspec-flux, store: openspec-store
│   ├── schemas/openspec-flux/# schema + templates (read-only projection)
│   ├── specs/                # main specs source of truth
│   ├── changes/              # active (in-progress) changes
│   └── changes/archive/      # archived changes
├── rules/                    # governance rules (core.md)
├── skills/                   # synced upstream skills (pinned SHAs)
├── scripts/                  # sync.sh, check-links.sh, init-destination.sh
├── manifest.yaml             # human-readable upstream manifest
├── lock.json                 # deterministic pinned SHAs (no floating refs)
└── SETUP.md                  # step-by-step setup and usage
```

---

## 🚀 Getting started

See [`SETUP.md`](SETUP.md) for prerequisites, clone, sync, verify, bump,
destination init, and promote workflows.

---

## 🧩 Upstream skills (pinned)

| Skill           | Upstream repo                                               | Target                 | Pinned SHA                                 |
| --------------- | ----------------------------------------------------------- | ---------------------- | ------------------------------------------ |
| mattpocock      | https://github.com/mattpocock/skills.git                    | skills/mattpocock      | `558baad362af1352fb24c7998d758ba15ed8d581` |
| scott-cc        | https://github.com/citadelgrad/scott-cc.git                 | skills/scott-cc        | `566ab636ae43c3db78e92e74153c78eea45e2239` |
| superpowers     | https://github.com/obra/superpowers.git                     | skills/superpowers     | `522986dabe61efd8bee711a6ffe30df679cf6195` |
| ui-ux-pro-max   | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill.git | skills/ui-ux-pro-max   | `c5bf3c9af7498dd38ffc0cf74b3c244208d42ea6` |
| habit-hooks     | https://github.com/habit-hooks/habit-hooks.git              | skills/habit-hooks     | `543db5536ed8be87fca5fe1eead09d6818b1e40d` |
| naming-analyzer | https://github.com/softaworks/agent-toolkit.git             | skills/naming-analyzer | `3027f20f3181758385a1bb8c022d4041dfb4de84` |
| session-handoff | https://github.com/softaworks/agent-toolkit.git             | skills/session-handoff | `3027f20f3181758385a1bb8c022d4041dfb4de84` |

All refs are full 40-char SHAs recorded in `lock.json` and `manifest.yaml`.
There are no floating refs (branches/tags/HEAD) and no `artifacts/` directory
in this control plane.

---

## 🛠️ Locally maintained skills (not upstream-synced)

The `skills/import/` directory contains locally maintained skill packs referenced
by `rules/core.md` and `openspec/schemas/openspec-flux/schema.yaml`. They are part of
openspec-store itself, not synced from upstream, so they are not in
`manifest.yaml` or `lock.json`.

---

## 📜 Rules

See `rules/core.md`: minimal vertical slices, TDD, mutation testing only on
`design.md` targets, habit-hooks coaching priority, no unapproved snoozes,
strict budgets, lazy skill gating, and no edits inside projected paths.

---

## 🔄 Promotion flow

Changes to rules/skills/schemas originate here:

1. Edit in `openspec-store`, commit on a feature branch.
2. `opsx-sample-store-repo/scripts/promote.sh` copies only approved `specs/` or
   `rules/` deltas to a branch/PR in `openspec-store` (never `artifacts/`).
3. Merge → `opsx-sample-store-repo/scripts/sync.sh` re-projects from `store_ref`.

---
