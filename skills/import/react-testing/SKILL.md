---
name: react-testing
description: Use when writing or reviewing React component and hook tests: test harness, boundaries, concise bodies, BDD context setup, and accessibility tests via axe-core.
license: MIT
metadata:
  category: testing
  triggers: [react-test, vitest, render, hook-test, bdd, axe-core, accessibility-test, frontend-test]
  source: internal
---

# React Testing

Apply the repo's React testing conventions to every component and hook test. One behavior per test, assert behavior not layout, keep bodies concise.

## Workflow

1. Render the component or hook via `util/tests` (`render()` with `appConfig` or `route` as needed).
2. Write one focused test per behavior, asserting on DOM presence/state rather than layout.
3. Add separate `await assert.accessible()` checks for default page renders and distinct UI states.

## Test harness

- Import `assert`, Vitest suite and lifecycle functions, `render`, and hook helpers through `util/tests`.
- Use `render()` for components. It installs `I18nProvider`, wraps rendering in React `act`, and returns the repo's `Screen`.
- Pass `appConfig` or `route` to `render()` when a component needs `AppConfigProvider` or `MemoryRouter`; do not assemble those providers in a component test helper. Hook-test wrappers remain explicit.
- Use `assert.inDocument` for DOM presence and `assert.hasClass` for class membership. Use whole-value `assert.equal` for returned frontend data.

## Test boundaries

- Give each behavior its own test.
- Make the test name describe exactly what its assertions prove. Test names that need "and" or "or" to stay accurate describe two tests — split them.
- Test behavior not layout. Assert that a section is present but not its position. Testing layout makes tests brittle to non-behavior changes.

## Concise test bodies

- Inline a `Screen` query into the assertion when the element is used once.
- Introduce a local element only when reused or when it clarifies a complex relationship.

```tsx
it("links to the privacy policy", async () => {
    const screen = await renderFooter();
    assert.equal(
        screen.getByText("Privacy Policy").getAttribute("href"),
        "https://www.opensesame.com/privacy",
    );
});
```

## BDD context setup

- Preserve experimental BDD setup: a `describe` may share arrange and act through `beforeEach`. Do not replace it with per-test setup unless asked.

## Accessibility tests

We use `axe-core` to detect WCAG 2.1 A and AA violations in rendered states.
- Due to `happy-dom`, `color-contrast` is excluded from assertions.
- At the page level, write one or two accessibility tests for the default render. They check the composed page, not every state.
- When a condition reveals substantially different UI (for example a panel, dialog, or form appears), test that state in the owning component's tests, so a failure points to the code responsible.
- Keep accessibility tests separate from functional tests.
- Render the visible state, then call `await assert.accessible()`.

## Non-Negotiable Constraint

Do not write implementation code for a tested behavior until a failing test for that behavior has been observed (TDD red phase). A test that already passes proves nothing about the new behavior.

## Anti-Rationalization

| Rationalization | Reality |
|---|---|
| "One test can cover two behaviors" | Test names needing "and" or "or" describe two tests. Split them. |
| "Assert position to be safe" | Layout assertions are brittle; assert presence and behavior only. |
| "Assemble providers in the test helper" | Use `render()` with `appConfig`/`route`; providers are wired by the harness. |
| "Skip accessibility on this page" | Page-level render gets one or two accessibility tests; complex states are tested in the owning component. |
