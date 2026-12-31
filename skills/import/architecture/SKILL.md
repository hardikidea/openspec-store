---
name: architecture
description: Use when a design or implementation needs View/ViewModel/Model separation: screen state and behavior as React hooks, business data and rules independent of React, composition over configuration.
license: MIT
---

# Architecture (View, ViewModel, Model)

Apply Model → ViewModel → View data-behavior separation to every UI screen. This keeps business rules free of React and screen behavior out of the Model.

## When to Use

- design.md introduces a new screen, page, or component
- A View component needs screen state or behavior factored out
- Business logic is leaking into React components (or vice versa)

## Workflow

1. Place domain data shapes and pure business rules in the **Model** (no React imports).
2. Encapsulate screen state, user actions, and Model calls in a **ViewModel** React hook.
3. Keep the **View** focused on rendering UI, displaying loading/error states, and forwarding actions to the ViewModel using composition.

## View — what the user sees and interacts with

- Renders UI
- Handles clicks and typing
- Displays loading and errors
- Passes actions to the ViewModel

## ViewModel — screen state and behavior

Written as a React hook (no "ViewModel" suffix in the name):

- Calls Models
- Prepares data for the View
- Handles user actions
- Decides what the View displays

## Model — business data and rules

Describes domain data and rules that exist without the UI:

- Contains business rules
- Must not depend on React

## Ask

- appearance → View
- screen behavior → ViewModel
- business rule → Model

## Composition

Prefer component/hook design that uses **Composition** over **Configuration**.

## Non-Negotiable Constraint

A Model must never import or depend on React. If a rule or data shape needs React, it belongs in the ViewModel, not the Model.
