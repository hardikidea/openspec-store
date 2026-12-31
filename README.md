# openspec-store — Control Plane

Canonical control plane for the hub-and-spoke OpenSpec workspace. This repo
holds the rules, synced upstream skills, canonical specs, the OpenSpec schema,
and the sync/promotion scripts. The execution plane (`app-repo`) projects
`rules/`, `skills/`, and `schemas/openspec-flux/` from here as read-only.

## Layout

```
openspec-store/
├── rules/                 # governance rules (core.md)
├── skills/                # synced upstream skills (pinned SHAs)
│   ├── mattpocock/        # mattpocock/skills -> skills/engineering
│   ├── scott-cc/          # citadelgrad/scott-cc -> skills
│   ├── superpowers/       # obra/superpowers -> skills
│   ├── ui-ux-pro-max/     # nextlevelbuilder/ui-ux-pro-max-skill (UI/design pages only)
│   ├── habit-hooks/       # habit-hooks/habit-hooks -> skills
│   ├── naming-analyzer/   # softaworks/agent-toolkit -> skills/naming-analyzer
│   ├── session-handoff/   # softaworks/agent-toolkit -> skills/session-handoff
│   └── import/            # locally maintained skill packs (not upstream-synced)
├── specs/                 # canonical proposal/spec/design artifacts
├── schemas/
│   └── openspec-flux/
│       ├── schema.yaml    # proposal -> specs -> design -> apply
│       └── templates/
│           ├── proposal.md
│           ├── spec.md
│           └── design.md
├── scripts/
│   └── sync.sh            # bump upstream SHAs + validate SKILL.md fixtures
├── manifest.yaml          # human-readable upstream manifest
└── lock.json              # deterministic pinned SHAs (no floating refs)
```

## Upstream skills (pinned)

| Skill | Upstream repo | Target | Pinned SHA |
|-------|---------------|--------|------------|
| mattpocock | https://github.com/mattpocock/skills.git | skills/mattpocock (from skills/engineering) | `558baad362af1352fb24c7998d758ba15ed8d581` |
| scott-cc | https://github.com/citadelgrad/scott-cc.git | skills/scott-cc (from skills) | `566ab636ae43c3db78e92e74153c78eea45e2239` |
| superpowers | https://github.com/obra/superpowers.git | skills/superpowers (from skills) | `522986dabe61efd8bee711a6ffe30df679cf6195` |
| ui-ux-pro-max | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill.git | skills/ui-ux-pro-max (UI/design pages only) | `c5bf3c9af7498dd38ffc0cf74b3c244208d42ea6` |
| habit-hooks | https://github.com/habit-hooks/habit-hooks.git | skills/habit-hooks (from skills) | `543db5536ed8be87fca5fe1eead09d6818b1e40d` |
| naming-analyzer | https://github.com/softaworks/agent-toolkit.git | skills/naming-analyzer (from skills/naming-analyzer) | `3027f20f3181758385a1bb8c022d4041dfb4de84` |
| session-handoff | https://github.com/softaworks/agent-toolkit.git | skills/session-handoff (from skills/session-handoff) | `3027f20f3181758385a1bb8c022d4041dfb4de84` |

All refs are full 40-char SHAs recorded in `lock.json` and `manifest.yaml`.
There are no floating refs (branches/tags/HEAD) and no `artifacts/` directory
in this control plane.

## Locally maintained skills (not upstream-synced)

The `skills/import/` directory contains 17 locally maintained skill packs
referenced by `rules/core.md` and `schemas/openspec-flux/schema.yaml` as
optional/required skills (e.g. `agent-coding-standards`, `architecture`,
`create-spec`, `design-story`, `domain-slices`, `implement`, `plan-story-tasks`,
`react-testing`, `review-code`, `semantic-commits`, `tighten`, `ui-ux-pro-max`
overlap). These are part of openspec-store itself, not synced from upstream, so
they are not in `manifest.yaml` or `lock.json`.

## OpenSpec CLI

The `openspec` CLI is used to validate/sync the schema and projections.

Install (example):
```bash
# if published as a package
npm install -g @openspec/cli   # or: pip install openspec-cli
# version check
openspec --version
openspec schema validate schemas/openspec-flux/schema.yaml
```

> Note: `openspec` CLI install/version checks are environment-specific. If the
> CLI is not on `PATH`, `scripts/sync.sh --check` still validates SKILL.md
> frontmatter and relative links using only `python3` and `jq`.

## scripts/sync.sh usage

```bash
# Re-project all skills at pinned SHAs and validate fixtures
./scripts/sync.sh

# Idempotent check mode (CI): exit non-zero on invalid SKILL.md fixtures
# or broken relative links
./scripts/sync.sh --check

# Bump a skill to latest HEAD and rewrite manifest.yaml + lock.json
./scripts/sync.sh --bump mattpocock

# Best-effort repair of common frontmatter issues
./scripts/sync.sh --fix
```

`--check` sets an implicit idempotency self-test: the skills tree must not
change during validation, and the command must exit 0 when all fixtures are
valid.

## Rules

See `rules/core.md`: minimal vertical slices, TDD, mutation testing only on
`design.md` targets, habit-hooks coaching priority, no unapproved snoozes,
strict budgets (`proposal.md` < 150 lines, `design.md` < 250 lines), lazy
skill gating, and no edits inside projected paths.

## One-click destination setup

Configure any destination repo (e.g. `opsx-sample-store-repo`) from this control plane:

```bash
./scripts/init-destination.sh <dest-repo-path> [store-ref-sha]
```

What it does:
1. Re-projects read-only artifacts from `openspec-store@store_ref`
2. Symlinks every skill in `skills/` to `dest/.opencode/skills/`
3. Copies `.opencode/commands/` (opsx-flux slash commands) to destination
4. Copies `schemas/openspec-flux/` to destination
5. Installs pre-commit guard (blocks projected-path edits unless `OPENSPEC_SYNC=1`)
6. Runs `npm install`, `npm test`, `bin/openspec --version`

Result: all seven skills mapped (mattpocock, scott-cc, superpowers, ui-ux-pro-max, habit-hooks, naming-analyzer, session-handoff) and ready to run `/opsx-flux-explorer`.

## Promotion flow

Changes to rules/skills/schemas originate here:
1. Edit in `openspec-store`, commit on a feature branch.
2. `opsx-sample-store-repo/scripts/promote.sh` copies only approved `specs/` or `rules/`
   deltas to a branch/PR in `openspec-store` (never `artifacts/`).
3. Merge → `opsx-sample-store-repo/scripts/sync.sh` re-projects from `store_ref`.
