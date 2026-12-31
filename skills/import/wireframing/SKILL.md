---
name: wireframing
description: >-
  Use when the user requests wireframing or provides relevant inputs for
  creating text-based wireframes at low, mid, and high fidelity with component
  inventories, interaction annotations, and responsive breakpoint
  specifications.
license: MIT
metadata:
  category: design
  triggers: [wireframe, wireframing, ascii, layout, prototype, responsive, breakpoint, component inventory, interaction]
  source: awesome-ai-agent-skills
  author: AI Agent Skills Community
  version: 1.0.0
---

# Wireframing

Produce wireframes at three fidelity levels — low-fi (block layouts and
content hierarchy), mid-fi (defined components with placeholder content), and
high-fi (pixel-accurate specs with real content, spacing values, and
interaction notes). Since the agent works in text, wireframes are rendered as
ASCII/box-drawing layouts or structured component specifications with precise
dimensions. Each wireframe includes a component inventory, interaction
annotations, and responsive breakpoint behavior.

## When to Use

- The user requests a wireframe for a screen or page.
- Low, mid, or high-fidelity layouts are needed to communicate structure
  before implementation.
- A component inventory with interaction annotations and responsive behavior
  must be specified.

## Workflow

1. **Clarify the Screen and Its Purpose** — Identify which screen or view to
   wireframe, its role in the user flow, and the primary user action on that
   screen. Determine the target platform (desktop web, tablet, mobile) and any
   framework constraints (e.g., Bootstrap grid, Material Design components).
   This scoping prevents wireframes from growing beyond their intended focus.

2. **Define the Component Inventory** — List every UI component the screen
   requires: navigation bars, headings, cards, forms, buttons, tables, modals,
   tooltips, empty states, and loading states. For each component, note its
   content requirements (label text, data fields, image dimensions) and its
   interactive behavior (clickable, expandable, draggable, editable). This
   inventory becomes the wireframe's bill of materials.

3. **Create the Low-Fidelity Layout** — Produce a block-level layout showing
   content zones and their spatial relationships. Use ASCII box drawing to
   represent regions. Focus on information hierarchy: what the user sees
   first, second, third. Do not specify exact pixel values or real content at
   this stage — use labels like `[Hero Image]`, `[Product Grid 3×2]`, `[CTA
   Button]`.

4. **Elevate to Mid-Fidelity** — Replace placeholder labels with
   representative content. Add specific component types (dropdown vs. radio,
   text input vs. textarea), define column counts and approximate proportions,
   and note key spacing relationships (e.g., "16px gap between cards"). Include
   navigation states (active tab, breadcrumb trail) and basic content hierarchy
   (heading levels, body text, captions).

5. **Produce High-Fidelity Specifications** — Add exact dimensions, spacing
   values (in px or rem), typography specs (font, size, weight, line-height),
   color token references, border-radius values, and shadow levels. Annotate
   every interactive element with its behavior: hover state, focus state, click
   action, validation rules, error messages. Include responsive breakpoint
   notes describing what changes at each breakpoint.

6. **Document Responsive Behavior** — For each wireframe, specify layout
   changes at mobile (< 640px), tablet (640-1023px), and desktop (≥ 1024px).
   Describe which components stack, collapse, hide, or reflow. Note touch
   target sizes for mobile (minimum 44x44px) and any gesture interactions
   (swipe to dismiss, pull to refresh).

## Usage

Provide the agent with the screen name, its purpose, the target platform, and
the desired fidelity level. Include any existing design system tokens or
component library references. The agent will produce a wireframe with a
component inventory and interaction annotations.

## Best Practices

- Start at the lowest fidelity that answers the current question: if the
  question is "what content goes on this page?", a low-fi block layout is
  sufficient. Do not produce pixel specs when the layout itself is still
  undecided.
- Include empty and error states in every wireframe: a screen that only shows
  the happy state is incomplete. Wireframe what the user sees when there is no
  data, when a request fails, and when validation errors appear.
- Annotate interactions, not just layout: static wireframes omit critical
  design decisions. Note what happens on tap, swipe, hover, and focus for
  every interactive element directly on the wireframe.
- Use real representative content, not lorem ipsum: real content exposes
  layout problems that placeholder text hides — long names that overflow, short
  descriptions that leave awkward whitespace, numbers with varying digit
  counts.
- Specify responsive behavior alongside the wireframe: a wireframe without
  breakpoint notes will be interpreted differently by every developer. State
  explicitly what stacks, collapses, hides, or reflows at each breakpoint.
- Maintain a component inventory per screen: list every component with its
  content requirements and interaction behavior. This inventory serves as a
  checklist for both design review and development implementation.

## Edge Cases

- **Screen requires infinite scroll or pagination** — wireframe the initial
  loaded state, the loading-more indicator (skeleton rows or spinner), and the
  end-of-list state ("No more results"). Note the scroll trigger point (e.g.,
  "Load more when 200px from bottom").
- **Content is user-generated and length is unpredictable** — show the
  wireframe with both a minimal-content version (one-word title, no
  description) and a maximal-content version (100-character title, full
  paragraph description). Define truncation rules: max lines, ellipsis
  behavior, "Show more" toggle.
- **Screen must support multiple user roles** — if an admin sees edit/delete
  buttons that a viewer does not, wireframe both variants and label them
  clearly. Note which elements are conditionally visible and what controls
  their visibility.
- **Offline or slow connection state** — wireframe a skeleton/placeholder
  version of the screen that appears while data loads. Include an explicit
  error state for failed network requests with a retry action.
- **Accessibility requirements affect layout** — if the wireframe includes
  color-only status indicators (red/yellow/green dots), add a text label or
  icon alternative. Note minimum tap target sizes (44x44px) for all
  interactive elements in the mobile wireframe.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [user-flow-mapping] for the journeys this wireframe is part of.
- See [frontend-design] for implementing the wireframe in code.
- See [accessibility-testing] for auditing the wireframe's accessibility.
