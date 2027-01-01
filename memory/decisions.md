repo-specific AGENTS.md | standard name is AGENTS.md not AGENT.md | avoids wrong-root-file
memory/ per repo | lightweight load-on-demand | less tokens per agent
TEMPLATE.md | single source of truth | deterministic format
openspec-flux artifacts approved | proposal.md, spec.md, design.md all set to approved | unblocks /opsx-flux-apply entry gate
stryker scoped to changed files | concurrency 4->8, root mutate narrowed to src/auth/**/*.ts, run once before commit not during TDD | speeds up apply gate
