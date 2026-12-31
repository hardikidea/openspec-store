---
name: create-spec
description: Use when extracting a behavioral spec from proposed work, defining contracts and interfaces only.
license: MIT
---

# Create Spec

STARTER_CHARACTER = 📜

## Workflow

### Step 1: Identify the capabilities

List every capability the proposed work touches and mark each one new or existing. Read the current spec of every existing capability.

### Step 2: Write the spec

Write one spec per capability. Follow the template `references/TEMPLATE.md`, keeping only the sections the work needs.

- A new capability opens with `## Purpose`: one or two sentences, at least 50 characters. An existing capability has no `## Purpose`.
- Each requirement states one behavior with SHALL or MUST, in a concise description (limit 500 characters but less is better).
- Each requirement has at least one scenario.
- MODIFIED carries the whole existing requirement block, header text unchanged, with every scenario.
- Every behavior a MODIFIED requirement changes is covered by a scenario.
- Behavior added beside an existing requirement goes under ADDED.
- REMOVED carries a Reason and a Migration.

### Step 3: Review the spec

Check every requirement and scenario against every rule below, and fix each violation.

- The language describes behavior, never implementation.
- Implementation details and visual design concerns live in the design document.
- Each THEN is observable behavior or change in system state.
- A requirement's description adds only what its scenarios do not already say.
- Requirements are sliced to keep each one's scenarios few, so later MODIFIED blocks stay small.
- The spec describes the product in its own terms, without referring to the legacy Moodle app.

Done when a full pass finds no violation.
