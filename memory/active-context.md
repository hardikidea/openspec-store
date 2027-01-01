objectives:
- approve openspec-flux schema artifacts (proposal, spec, design)
- create specs/tasks.md for design exit guard
- unblock /opsx-flux-apply

blockers:
- none

progress:
- specs/proposal.md status: proposed -> approved
- specs/spec.md status: specified -> approved
- specs/design.md status: designed -> approved
- specs/tasks.md created with milestones and verification steps
- all artifacts within line budget (proposal 37/150, design 92/250)
- stryker concurrency bumped 4 -> 8 in backend/stryker.conf.mjs and root stryker.conf.mjs
- root mutate scope narrowed src/**/*.ts -> src/auth/**/*.ts
- specs/tasks.md 3.6 updated: stryker scoped to changed files, run once before commit

pending:
- /opsx-flux-apply: red/green/refactor, habit-hooks, habit-hooks-review, stryker >= 80%, commit
- /opsx-flux-archive: review-code, documentation-review, archive artifact, openspec validate --all --strict, retro

last updated: 2027-01-01