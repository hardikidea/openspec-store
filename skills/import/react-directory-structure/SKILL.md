---
name: react-directory-structure
description: Scaffold and enforce a scalable, feature-sliced React directory structure with strict barrel export boundaries.
when_to_use: Use when creating a new React project, scaffolding a new feature folder (e.g., "create a new feature called checkout"), or refactoring messy/flat component folders into a scalable structure. Do NOT use for debugging runtime errors or general React syntax questions.
allowed-tools: Read, Write, Bash, Glob
---

# React Directory Structure Skill

Enforce a **Feature-Sliced Architecture** so code scales cleanly without cross-feature spaghetti imports.

## Target Directory Layout

```text
src/
├── app/                  # App entry, global providers, router setup
├── pages/                # Thin route-level views (compose features + layouts)
├── features/             # Isolated domain modules (e.g., auth, checkout, profile)
│   └── <feature-name>/
│       ├── components/   # UI specific to this feature
│       ├── hooks/        # Hooks specific to this feature
│       ├── services/     # API calls & data mappers for this feature
│       ├── store/        # Local state / slices for this feature
│       ├── types.ts      # Feature-scoped TypeScript interfaces
│       └── index.ts      # PUBLIC API BARREL (only export what other features need)
├── shared/               # Reusable across 2+ features
│   ├── ui/               # Dumb UI primitives (Button, Input, Modal)
│   ├── hooks/            # Generic hooks (useDebounce, useLocalStorage)
│   ├── lib/              # Configured third-party clients (axios, queryClient)
│   └── utils/            # Pure helper functions (formatDate, currency)
└── assets/               # Static images, fonts, global CSS
```

## Strict Rules

1. **Colocation First.** Keep components, tests (`*.test.tsx`), and styles next to the feature that owns them. Move code to `shared/` only when used by **two or more** features.
2. **Unidirectional Flow.** `app/` -> `pages/` -> `features/` -> `shared/`. Never import from `pages/` into `features/`, or from `features/` into `shared/`.
3. **No Cross-Feature Deep Imports.** Feature A must never import internal files from Feature B (e.g., `import { X } from '@/features/auth/components/X'` is forbidden). Always import from the feature's root `index.ts` (`import { X } from '@/features/auth'`).
4. **Naming Conventions.**
   * Components & Component folders: `PascalCase` (`UserCard.tsx` or `UserCard/UserCard.tsx`)
   * Hooks: `camelCase` prefixed with `use` (`useAuth.ts`)
   * Feature & utility folders: `kebab-case` (`user-profile/`)

## Execution Steps

1. **Inspect** existing `src/` layout using `Glob` before creating files so existing routing (React Router vs. Next.js `app/`) is respected.
2. **Scaffold** only the folders needed for the requested feature or setup (avoid empty placeholder folders).
3. **Create `index.ts`** at the root of any new feature exporting only its public components, hooks, and types.
4. **Report** the exact tree created and show the import path other modules should use.
