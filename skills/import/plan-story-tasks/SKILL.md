---
name: plan-story-tasks
description: Use when creating tasks for a story, grouped by milestone with prerequisite refactors and deploy gates.
license: MIT
---

# Plan Story Tasks

## Workflow

Follow these four steps to produce a deployable, TDD-shaped task plan.

## Step 1: Review the design and survey the codebase

After reviewing design, specs and related context documents, review the codebase to determine all files that will need to be created or modified as part of the full completion of all specs.

## Step 2: Identify prerequisite refactorings

Analyze the existing code to look for potential refactoring to do first in order to make the implementation tasks easier to implement ("make the change easy then make the change"). That should become a prerequisite task group before other task groups.

## Step 3: Write the task plan

Tasks should be grouped into task groups with detailed checklist of tasks within each task group.

### Task group constraints:

- Task groups should cover a set of related functionality in a way that can reasonably be reviewed together.
- This repo uses **trunk-based development**: task groups should be sized to be potentially integrated to `main` and deployed to dev and prod.
- The task group does **not** need to be functionally releasable on its own. It just needs to be safely deployable. If not functionally releasable, it should be behind a feature flag or keystone.
- The task group should include tasks that fully cover everything needed in order to be safely deployable on its own: (no half-applied migrations, no dangling references, no broken imports). A reviewer reading just this task's commits could approve it without context from later tasks.

### Task constraints:

- Where applicable, tasks are TDD-shaped (test first where possible) for a single test and indicate the test description (eg. "it returns pending while the first page loads") and whether the test is a unit or integration test.
- Tasks should specify the files in question.
- Tasks should reference the governing skills or conventions that should be used as part of task implementation
- Order tasks by dependency (what must be done first?)
- Each task MUST state how to verify completion (a test, command, observable behavior, or delivered artifact). Put the verification in that task's checkbox description.

## Step 4: Review the task plan and iterate

For each task group in the draft, run this loop until it stabilizes:

1. **Estimate the cycles.** "Implement repo method to pass the test" → roughly one cycle, ~15 min. "Implement repo method + service + controller + frontend gate" → four to six cycles. Slice the latter.
2. **Estimate the dependency depth.** If the task can't be merged without two later tasks also landing first, restructure: introduce a flag, keystone the wiring, or split at the integration seam.
3. **Slice.** Common slice points:
   - **Layer boundary** (repo / service / controller / route / frontend) — each layer is its own task.
   - **Migration vs. code** — schema change ships ahead of the code that uses it (backward-compatible migrations only — see `migration-conventions`).
   - **Add-then-wire** — task N introduces the new code under a flag or behind a keystone; task N+1 wires it in / promotes the flag.
   - **Per-acceptance-criterion** — each acceptance criterion often becomes its own task or small task group.
   - **Test seam** — a task that introduces a new abstraction (`refactor-process` Rule 3) splits cleanly into "test the extracted unit" + "wire the extraction at the call site" + "clean up duplicate tests."
4. **Re-check both constraints on the sliced result.** Loop until every task satisfies both. If slicing leaves a task at fewer than ~3 lines of behavior, you've overshot — merge it back with a sibling that shares its test seam.

**IMPORTANT: Follow the `template` from `openspec instructions tasks` exactly.** The apply phase parses checkbox format to track progress. Tasks not using `- [ ]` won't be tracked.
