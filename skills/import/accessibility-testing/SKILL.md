---
name: accessibility-testing
description: >-
  Use when the user requests accessibility testing or provides relevant inputs
  for auditing web interfaces against WCAG 2.1 AA/AAA standards, identifying
  violations, and producing actionable remediation reports with code fixes.
license: MIT
metadata:
  category: design
  triggers: [accessibility, wcag, a11y, axe-core, screen reader, contrast, aria, compliance]
  source: awesome-ai-agent-skills
  author: AI Agent Skills Community
  version: 1.0.0
---

# Accessibility Testing

Perform thorough accessibility audits of web pages and components against the
Web Content Accessibility Guidelines (WCAG) 2.1 at AA and AAA conformance
levels. Identify violations across four principles — Perceivable, Operable,
Understandable, Robust — and generate structured compliance reports with
specific code fixes. Covers automated checks (color contrast, missing alt text,
ARIA misuse), semi-automated checks (keyboard navigation flows, focus
management), and manual check guidance (screen reader announcements, cognitive
load).

## When to Use

- The user requests accessibility testing of a web page or component.
- A WCAG 2.1 AA or AAA conformance audit is required.
- Remediation reports with concrete before-and-after code fixes are needed.

## Workflow

1. **Define Audit Scope and Conformance Target** — Determine which pages,
   components, or user flows to audit, and whether the target is WCAG 2.1 AA
   (most common legal requirement) or AAA (highest conformance). Identify the
   assistive technologies to consider: screen readers (NVDA on Windows,
   VoiceOver on macOS/iOS, TalkBack on Android), keyboard-only navigation, and
   magnification tools.

2. **Run Automated Scans** — Execute automated accessibility analysis using
   axe-core or Lighthouse. These tools detect approximately 30-40% of WCAG
   violations automatically, including missing alt attributes, insufficient
   color contrast ratios, missing form labels, duplicate IDs, invalid ARIA
   roles, and missing document language. Capture each violation with its WCAG
   criterion reference (e.g., 1.4.3 Contrast Minimum), severity (critical,
   serious, moderate, minor), the affected HTML element, and the CSS selector
   path.

3. **Perform Keyboard Navigation Testing** — Manually trace every interactive
   flow using only Tab, Shift+Tab, Enter, Space, Escape, and arrow keys. Verify
   that focus order matches visual order, that focus indicators are visible
   (minimum 2px outline with 3:1 contrast), that modal dialogs trap focus
   correctly, and that no keyboard traps exist. Document any flow where a
   keyboard user cannot complete a task that a mouse user can.

4. **Test with Screen Readers** — Navigate the page with at least one screen
   reader to verify that all content is announced correctly. Confirm that
   images have meaningful alt text (or `alt=""` for decorative images), that
   headings form a logical hierarchy (no skipped levels), that landmarks
   (`<nav>`, `<main>`, `<aside>`) are present, and that dynamic content
   updates are announced via `aria-live` regions.

5. **Generate the Compliance Report** — Produce a structured report organized by
   WCAG principle and criterion. For each violation, include: the criterion
   number and name, the severity level, the affected element's HTML snippet, an
   explanation of why it fails, and the specific code fix. Include a summary
   table with pass/fail counts per principle and an overall conformance
   statement.

6. **Provide Remediation Code** — For every violation, supply a concrete
   before-and-after code snippet showing the exact fix. Group fixes by component
   or page region so developers can address them systematically rather than one
   element at a time.

## Usage

Provide the agent with a URL, a block of HTML, or a React/Vue component.
Specify the target conformance level (AA or AAA) and any assistive technology
requirements. The agent will audit the content and return a structured report
with code fixes.

## Best Practices

- Run automated tools first, but never rely on them alone: axe-core catches
  roughly 30-40% of WCAG issues. The remaining 60-70% require manual keyboard
  testing, screen reader verification, and cognitive review.
- Test with real screen readers, not just ARIA validators: an element may have
  correct ARIA markup but still produce confusing announcements. VoiceOver and
  NVDA sometimes interpret the same markup differently.
- Fix critical and serious issues before moderate ones: prioritize violations
  that completely block access (missing keyboard operability, no alt text on
  functional images) over cosmetic issues (minor contrast shortfalls on
  decorative elements).
- Use semantic HTML before reaching for ARIA: a `<button>` needs no
  `role="button"`. A `<nav>` needs no `role="navigation"`. ARIA is a repair
  tool for situations where semantic HTML is not sufficient, not a replacement
  for it.
- Include accessibility checks in CI pipelines: run axe-core or pa11y in
  automated tests so new violations are caught before they reach production.
  Fail the build on critical violations.
- Document accessibility decisions: when a component intentionally deviates
  from a guideline (e.g., a custom combobox pattern), document the rationale
  and the alternative approach used to maintain equivalent access.

## Edge Cases

- **Single-page applications with client-side routing** — page navigation does
  not trigger a browser page load, so screen readers are not notified of the
  new content. Use an `aria-live="polite"` region to announce route changes, or
  programmatically move focus to the new page's `<h1>`.
- **Dynamic content loaded after initial render** — content injected via
  JavaScript after page load is invisible to screen readers unless wrapped in an
  `aria-live` region or focus is explicitly managed. For toast notifications
  use `aria-live="assertive"`; for feed updates use `aria-live="polite"`.
- **Complex data tables** — tables with merged cells, nested headers, or
  sortable columns require explicit `scope`, `headers`, and `aria-sort`
  attributes. Test that a screen reader user can understand which header
  applies to each data cell.
- **Custom interactive widgets (sliders, date pickers, comboboxes)** — these
  have no native HTML equivalent. Follow the WAI-ARIA Authoring Practices 1.2
  patterns exactly, implementing the full keyboard interaction model specified
  for each widget type.
- **Third-party embedded content (iframes, widgets)** — you cannot fix
  accessibility inside a third-party iframe. Document the issue, add a
  descriptive `title` attribute to the `<iframe>`, and provide an accessible
  alternative when the embedded content is critical to the user flow.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [frontend-design] for building accessible components from the start.
- See [wireframing] for wireframes that include accessibility annotations.
