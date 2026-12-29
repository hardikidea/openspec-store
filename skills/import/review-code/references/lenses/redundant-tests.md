# Lens: Redundant Tests

Tests that can be deleted or merged without losing coverage.

## The Question

Why is that test required? Justify it.

## How to Spot

- A change in behavior breaks more than one test.
- Two tests assert the same observable effect of the same behavior.
- A caller's test re-derives a behavior a lower unit already owns and pins.
- A test validates more than one thing.

## Process

Name all locations and the shared behavior. Then:

Compare observable effects to decide whether two tests are equivalent.

Find the owning unit: the layer whose code branches on the behavior, per "Test each behavior at the layer that decides
it" in `testing-conventions`. Search the owner's tests outside the diff too; the test that pins the behavior often
landed earlier. If the owner's test pins it, don't duplicate that test.

Say which remedy applies: delete, merge, or move to the owner.

## Trade-off

Sociable tests let one behavior change break several tests through shared collaborators. That is expected, but it does
not license a test per value at a layer that only passes the outcome along.

## Go Deeper

Which test would a newcomer read first to learn this behavior - and is that the one surviving?

Is the test the only outside caller of a public method? Deleting the test narrows it back to private.
