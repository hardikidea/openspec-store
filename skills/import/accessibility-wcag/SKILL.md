---
name: accessibility-wcag
description: Use when a design.md targets UI/design pages or e2e surface to ensure WCAG 2.1 AA conformance in test selectors, ARIA roles, color contrast, keyboard navigation, and focus management.
license: MIT
metadata:
  category: accessibility
  triggers: [wcag, accessibility, a11y, aria, focus, contrast, keyboard, e2e-selectors, design-pages]
  source: internal
---

# Accessibility / WCAG 2.1 AA

Apply WCAG 2.1 AA conformance checks to any design that touches rendered UI or its automated test surface.

## When to Use

- design.md targets UI/design pages (loaded lazily via ui-ux-pro-max)
- e2e test selectors or page objects interact with visible controls
- New components, forms, modals, or navigation are introduced

## Workflow

1. Anchor selectors to `data-testid` or semantic HTML/ARIA roles (never appearance classes, text, or DOM position).
2. Verify every modified or new page/component against the WCAG 2.1 AA checklist.
3. Write e2e page objects using purpose-named, role/test-id locators.

## Selection Rules (Do Not Rely On)

Never select elements by fragile, presentation-coupled attributes in tests or
production UI:

- Do **not** select by CSS classes that describe appearance (`.btn-primary`, `.card`).
- Do **not** select by visible text that may change with copy or locale.
- Do **not** select by position (`:nth-child`, `:first-child`).

Use stable, semantic, accessibility-anchored selectors instead:

- Prefer `data-testid` attributes for e2e page-object selectors.
- Prefer native semantic HTML (`<button>`, `<input>`, `<nav>`, `<main>`, `<heading>`).
- Expose ARIA roles/labels only when native semantics are insufficient.
- Keep `id` attributes stable and unique.

## WCAG 2.1 AA Checklist

Per page or component added/modified:

- [ ] All interactive controls are keyboard reachable and activatable.
- [ ] Focus order follows DOM order; no trapped focus.
- [ ] Visible focus indicator present (contrast ≥ 3:1 against adjacent).
- [ ] Text contrast ≥ 4.5:1 (normal) / 3:1 (large); UI components ≥ 3:1.
- [ ] Images convey meaning via `alt`; decorative images use `alt=""`.
- [ ] Form fields have associated `<label>` or `aria-label`.
- [ ] Page has a unique `<h1>`; heading hierarchy is not skipped.
- [ ] Language attribute set on `<html>`.
- [ ] Status messages conveyed to assistive tech via `aria-live` where dynamic.

## E2e Page-Object Guidance

When writing page objects (see app-repo `e2e/pages/`):

- Anchor selectors to `data-testid` or ARIA roles, never classes/text.
- Name locators after the user-facing purpose (`submitButton`, not `btn1`).
- Assert on role + accessible name where a sighted user would perceive intent.

## Non-Negotiable Constraint

A design.md targeting UI/design pages is not complete until its
accessibility-wcag checklist items are addressed or explicitly waived with an
approved amendment proposal.md.

## Anti-Rationalization

| Rationalization | Reality |
|---|---|
| "Tests don't need accessibility" | Test surface mirrors production UI; brittle selectors break both. |
| "We'll add ARIA later" | Retrofitting semantics is costlier than designing them in. |
| "data-testid is enough" | test-id targets automation; WCAG targets assistive tech. Both are required. |
