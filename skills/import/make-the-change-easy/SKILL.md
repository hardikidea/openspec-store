---
name: make-the-change-easy
description: Use when finding refactorings that make proposed work easier before implementing.
license: MIT
---

# Make the Change Easy, Then Make the Easy Change

STARTER_CHARACTER = 🧹

## Workflow

### Step 1: Survey the code

Open the files the proposed work touches. Read them, don't just grep them, so their conventions load.

### Step 2: Find the awkward changes

Find where the proposed work would be awkward to make in the code as it stands. Propose the refactoring that removes the awkwardness.

Example: the work adds a branch to a long function that already mixes several concerns. Extract the part being changed into its own function first, so the new branch lands in a small, focused place.

### Step 3: Record the prep refactorings

List each refactoring: what changes and why it makes the proposed work easier. If you defer one, say why.
