---
name: semantic-commits
description: Use when writing a commit message or discussing commit prefixes, commit conventions, or semantic commits. Follows intent-prefix conventions.
license: MIT
---

# Semantic Commits

Every commit message starts with one intent prefix that names *why* the change exists:

```
<prefix>: <summary>
```

| Prefix       | Intent                                                                          |
|--------------|---------------------------------------------------------------------------------|
| `feat`       | New behavior or feature                                                         |
| `fix`        | A correction to existing behavior that was wrong or missing                     |
| `clean`      | A refactor or structural change with no behavior change                         |
| `test`       | A test-only change (e.g. adding a test that already passes but is still useful) |
| `doc`        | A document creation or update                                                   |
| `spec`       | A specification creation or update (e.g. OpenSpec)                              |
| `build`      | A change to the build system (e.g. npm or build scripts, modifying a lint rule) |
| `ai-tooling` | An update to our AI tooling (e.g. a `SKILL.md`)                                 |

Pick the one prefix that matches the commit's intent.

## Workflow

1. Determine the primary intent of the staged change.
2. Select the matching `<prefix>` from the table above.
3. Format the commit subject as `<prefix>: <summary>`.
