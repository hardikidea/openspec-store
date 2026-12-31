---
name: frontend-design
description: >-
  Use when the user requests frontend design or provides relevant inputs for
  designing and building production-ready frontend interfaces with design
  systems, responsive layouts, accessible components, and dark mode support.
license: MIT
metadata:
  category: design
  triggers: [frontend, ui, react, vue, tailwind, css, responsive, dark mode, design system, components]
  source: awesome-ai-agent-skills
  author: AI Agent Skills Community
  version: 1.0.0
---

# Frontend Design

Design and implement frontend interfaces that are visually polished,
responsive, accessible, and maintainable. Work with design systems — component
libraries, spacing scales, color tokens, and typography scales — to produce
consistent UI code. Output production-ready HTML, CSS (including Tailwind CSS),
and framework components (React, Vue, Svelte) with WCAG-compliant
accessibility and dark mode support built in.

## When to Use

- The user requests frontend interface design or implementation.
- Production-ready HTML, CSS, or framework components (React, Vue, Svelte) are
  needed with responsive behavior and dark mode.
- A design system (spacing, color, typography tokens) must be established or
  applied.

## Workflow

1. **Analyze Requirements and Constraints** — Identify the target platforms
   (desktop, tablet, mobile), the framework in use (React, Vue, plain HTML),
   the styling approach (Tailwind, CSS Modules, styled-components), and any
   existing design tokens or brand guidelines. Determine the key pages or
   components needed and their priority order.

2. **Establish the Design System Foundation** — Define the core tokens before
   writing any component code. This includes a spacing scale (4px base: 4, 8,
   12, 16, 24, 32, 48, 64), a type scale (xs through 4xl with corresponding
   line-heights), a color palette with semantic tokens (primary, secondary,
   success, warning, error, neutral) in both light and dark variants, and
   border-radius and shadow tokens. These tokens ensure every component is
   visually consistent.

3. **Build Components with Variants** — Implement each component with clearly
   defined variants (size, color, state). Use props or CSS classes to control
   variants rather than duplicating markup. Include all interactive states:
   default, hover, focus-visible, active, disabled. Ensure every interactive
   element has a visible focus ring for keyboard navigation.

4. **Implement Responsive Layouts** — Use CSS Grid for two-dimensional page
   layouts and Flexbox for one-dimensional component alignment. Define
   breakpoints (sm: 640px, md: 768px, lg: 1024px, xl: 1280px) and design
   mobile-first, layering complexity at larger breakpoints. Test that no
   horizontal scrolling occurs and that tap targets meet the 44x44px minimum on
   touch devices.

5. **Integrate Accessibility from the Start** — Apply semantic HTML elements
   (nav, main, article, section, aside) before adding ARIA attributes. Ensure
   color contrast meets WCAG 2.1 AA (4.5:1 for normal text, 3:1 for large
   text). Add `aria-label`, `aria-describedby`, and `role` attributes only
   where semantic HTML is insufficient. Test keyboard navigation order with Tab
   and Shift+Tab.

6. **Add Dark Mode Support** — Implement dark mode using a CSS custom property
   strategy or Tailwind's `dark:` variant. Swap background, text, and border
   tokens while preserving sufficient contrast ratios. Avoid pure black
   (`#000`) backgrounds — use a dark gray (`#0f172a` or `#1e293b`) for reduced
   eye strain. Ensure images, shadows, and elevation levels adapt appropriately.

## Usage

Provide the agent with a description of the interface you need, including the
framework, styling approach, and any existing design tokens. The agent will
produce component code with responsive behavior, accessibility attributes, and
dark mode support included.

## Best Practices

- Start with semantic HTML before styling: a `<button>` is always better than
  a styled `<div onClick>`. Semantic elements provide keyboard handling, screen
  reader announcements, and form submission behavior for free.
- Use design tokens, not hard-coded values: every color, spacing value,
  font-size, and shadow should reference a token. This makes theme changes and
  dark mode a matter of swapping token sets rather than hunting through
  component files.
- Design mobile-first, then enhance: write base styles for the smallest
  viewport. Add complexity at larger breakpoints with `min-width` media
  queries. This prevents desktop assumptions from breaking mobile layouts.
- Test with a keyboard before shipping: navigate every interactive flow using
  only Tab, Enter, Space, Escape, and arrow keys. If you cannot complete a task
  without a mouse, the component has an accessibility gap.
- Keep component APIs minimal: a component with 15 props is hard to use
  correctly. Favor composition (children, slots) over configuration (flags,
  mode strings). Split large components into smaller composable pieces.
- Measure performance on real devices: test on a mid-range Android phone over
  a throttled connection. Large DOM trees, unoptimized images, and excessive
  JavaScript bundles cause visible jank on constrained hardware.

## Edge Cases

- **User provides no design tokens or brand guidelines** — default to a
  neutral system: Inter or system-ui font stack, a slate gray neutral palette,
  and a blue primary accent. These are professional and inoffensive while
  remaining easy to customize later.
- **Content length varies wildly between instances** — use `min-height`
  instead of fixed `height`, `text-overflow: ellipsis` with `-webkit-line-clamp`
  for card descriptions, and test with both a single word and a full paragraph
  to verify layout stability.
- **Dark mode images look washed out or too bright** — apply a subtle
  `brightness(0.9)` filter to photographic images in dark mode. For decorative
  SVGs, swap fill colors using `currentColor` or CSS custom properties.
- **Right-to-left (RTL) language support required** — use logical CSS
  properties (`margin-inline-start` instead of `margin-left`,
  `padding-inline-end` instead of `padding-right`). Set `dir="rtl"` on the root
  element and verify layout mirrors correctly.
- **Target framework is unknown or the user wants plain HTML** — default to
  semantic HTML with vanilla CSS custom properties. The output can be adopted
  into any framework without refactoring.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [accessibility-testing] for auditing the built interface against WCAG.
- See [wireframing] for wireframes that precede component implementation.
- See [user-flow-mapping] for the user journeys the interface must support.
