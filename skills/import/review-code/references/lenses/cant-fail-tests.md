# Lens: Can't-Fail Tests

Tests, or claims within them, that can't fail: they pin something the spec says, not something the code does. There is no change to production code that would make them fail.

## The Question

Which line of production code makes each claim in this test true? Point to it.

## How to Spot

- A negative assertion (`not.toHaveBeenCalled`, "does not show", "is not returned", `toBeUndefined`) with no branch, guard, or filter in the SUT that decides it.
- No plausible mutation of the SUT turns it red.
- The test name echoes a spec "must not" or "should never" line, but the diff adds no code for it.
- The test asserts the absence of a field, call, or element that nothing in the code ever produces.
- The test name promises "only", "ignores", or "never", and nothing decides that part, even though the rest of the test is backed.
- The test passed the first time it ran: it was never red.
- The diff removes or moves code that backed an existing test outside the diff. Check the tests that call what changed.

## Process

Split each test into its claims: every assertion, and every promise in its name. One backed claim does not back the others.

For each claim, name the production code that decides it. Then mutate that decision in your head (remove the guard, invert the condition, drop the filter clause): would the claim go red? If no mutation of real code turns it red, nothing backs it.

If no mutation turns a claim red, the claim is pinning the spec, not the code. Say which remedy applies:

- Delete the claim: no code decides it. Drop the assertion, or cut the promise from the test name. Delete the whole test only when none of its claims are backed.
- Strengthen the test: code decides the claim and this test can reach it, but its input or assertions never exercise it. Change the input or add the assertion.
- Leave it to the test that reaches it: code decides the claim, but this test can't reach that code (e.g. SQL behind a nulled query). Cut the claim here if a test that reaches the code, such as an integration test, already pins it. Otherwise move it there.
- Flag missing code: the spec needs an active decision (a guard, a permission check, a filter) and the code only gets it right by accident. Hand this to the Spec/Plan/Intent axis instead of keeping the test.

## Trade-off

A negative test is backed when the code actively decides "no": a guard clause, an authorization check, a filter that excludes, a validation that rejects. Mutating that decision turns the test red, so keep it.

Only code in this repo backs a claim. A claim that only a library or the platform decides is testing that dependency: delete it. When our code chooses how to use the library (passes the label, picks the variant), that choice backs the claim.

Skip anything the type system or other tooling already rules out.

## Go Deeper

Would this test ever fail from a plausible change, or only from someone deliberately adding the forbidden behavior? Guarding against an imagined future change is speculative, like Speculative Generality in tests.

Is the test standing in for a missing implementation? A green test with no code behind it hides that gap.
