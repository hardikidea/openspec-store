---
description: >-
  Semantic versioning classification rules for dependency updates: fixed,
  patch, minor, major with corresponding actions.
metadata:
  tags: [semver, classification, update-type, patch, minor, major]
---

# Update Classification

Dependency updates are classified by semver risk level. Each class determines
whether the update is auto-applied or requires user approval.

## Classification Rules

| Class | Pattern | Example | Action | Rationale |
|-------|---------|---------|--------|-----------|
| Fixed | No `^`/`~` prefix, exact version | `1.2.3` | Skip | Intentionally pinned for reproducibility |
| PATCH | `~1.2.3` or `^1.2.3`, z changes | `1.2.3` → `1.2.4` | Auto-apply | Bug fixes only, backward compatible |
| MINOR | `^1.2.3`, y changes | `1.2.3` → `1.3.0` | Auto-apply | New features, backward compatible |
| MAJOR | `^1.2.3`, x changes | `1.2.3` → `2.0.0` | Prompt user | May contain breaking changes |

## Decision Flow

```
Is version pinned (no ^ or ~)?
├── YES → SKIP (fixed, intentionally locked)
└── NO → What changed?
    ├── Patch (z) → AUTO-APPLY
    ├── Minor (y) → AUTO-APPLY
    └── Major (x) → PROMPT USER
```

## Examples

```json
{
  "react": "^18.2.0",          // MINOR updates auto-applied
  "lodash": "~4.17.21",        // PATCH updates auto-applied  
  "typescript": "5.0.0",       // FIXED — skipped
  "express": "^4.18.2"         // MAJOR requires approval
}
```
