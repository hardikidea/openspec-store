---
name: create-tasks
description: Use when breaking down proposed work into tasks, grouped by milestone with verification steps.
license: MIT
---

# Create Tasks

STARTER_CHARACTER = 📋

## Workflow

### Step 1: Write the task plan

Create **Task Groups** that contain one or many check-listed **Tasks**. Follow the template `references/TEMPLATE.md`.

- Each Task Group contains related functionality that can be independently deployed and reviewed.
- A Task Group does not need to be releasable: it need not directly provide value to a user.
- Each Task is its own green commit. Never split red and green into separate Tasks.
- When a Task Group must be live in production before the next one is built, end it with a deploy gate Task: `- [ ] N.M Deploy gate: a human integrates and deploys Task Group N. Do not start Task Group N+1.`
- The plan ends with a validation Task Group. It is either a manual check by a human or something the agent can run.

### Step 2: Review the task plan

Review how the Task Groups are sliced. Re-slice until each one can be deployed without waiting for another Task Group to be implemented.

Good slices:

- Layer boundaries: ship something new in the backend as one Task Group, then use it in the frontend as another.
- Migration first: ship the migration as one Task Group, then the code that uses it as another.

Order the Task Groups so each one deploys on top of the ones before it.
