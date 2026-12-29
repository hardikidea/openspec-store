# Lens: Twins & First Instances

New code that either mirrors an existing unit or establishes a pattern the next change is likely to repeat. Duplication is cheapest to prevent before parallel implementations begin to drift.

## The Question

Is this change repeating an existing shape, or creating a shape the next change will repeat?

## How to Spot

- A new file has a sibling with the same role, suffix, or overall structure.
- Two units repeat the same error handling, option defaults, factory setup, or response mapping.
- Parsing, validation, data marshaling, authentication, or external-service behavior is implemented inline for the first time.
- A new test category or boundary interaction has no established helper or exemplar.
- The implementation was built by analogy, but the shared concept exists only in the author’s head.

## Process

For each new unit, find its closest analogue and compare them side by side. For each new kind of operation, search the codebase for an existing shared path.

If stable shared structure is visible, extract it before adding the new consumer. If the abstraction is still uncertain, keep the implementation local and record why and what future evidence should trigger reconsideration.

## Trade-off

Not every resemblance deserves an abstraction. Twins can share accidental structure, and a helper created for one consumer can guess the wrong future shape.

Keeping code inline is reasonable when it is trivial, the second use case is unclear, or the closest analogue is still changing. The warning point is when a second implementation would create competing places for the same behavior or policy.

## Go Deeper

What will the next implementation copy? Is the shared part a stable domain concept or incidental boilerplate? Are parallel variants already drifting? Would one policy change require edits in both? Does a wrapper genuinely centralize behavior, or merely hide duplicated structure behind another
name?
