---
name: implement
description: Use when implementing a scoped piece of work based on a spec or task list, or on a change agreed with the user in the current conversation.
license: MIT
---

# Implement

STARTER_CHARACTER = 🛠

## Workflow

Execute the task groups sequentially, verifying baseline, each task, and the final review.

## Step 0 — Identify the source of the work

- Task list: the work comes from task groups in a task file. Follow every step as written.
- Conversation: the change was agreed with the user in this conversation and has no task file. Restate it as a short ordered list of behaviors, and confirm the list with the user before starting. Treat the confirmed list as a single task group whose tasks are those behaviors.

## Step 1 — Establish baseline

Run `npm test` and `npm run habit-hooks`

If there are any test failures or habit-hooks issues **stop immediately and inform the user**.

## Step 2 — Implement Task Group

For each task group, implement the group using the `tdd` skill.

During each red–green–refactor cycle, run `npm run test:changed` before committing. Confirm the expected tests ran and had no failures. The `tdd` skill specifies to run all tests every time, but this is only required after the task is complete.

After each task:

1. Task list only: update the task to "done" and commit the task update alone with `doc: mark task <N> complete in <slug>`.
2. Inform the user of the current progress.
3. Continue with next task in the group.

## Step 3 — Complete the task group

After the group's final task is complete:

1. Run `npm test`
2. Run `npm run habit-hooks`
    - Remediate each finding, verify it, and commit it.
    - Rerun until it exits with code 0.
3. Inform the user of the current progress.
4. Continue with the next task group.

## Step 4 — Final Review After All Task Groups Complete

1. Review all changes made. Run in parallel:
    - the skill `review-code`.
    - the CLI command `coderabbit review --agent --committed --base-commit <base>`.
        - First run `coderabbit auth status`. If the user is not signed in, run
          `coderabbit auth login --agent` in the background, show the user the login URL it
          emits, ask them to sign in, and wait for the login to finish before the review.
        - If CodeRabbit can't run tell the user and continue with `review-code` alone.
2. Remediate each finding from either reviewer that you find accurate.
3. Clean up.
    - Fix and commit each reported problem, along with any reformatted files.
    - Rerun until checks exit with code 0.
4. Report the completion to the user.
