# Test Patterns for Nullables

Effective tests with Nullables follow specific patterns that differ from mock-based testing.

## Contents

- [Core Structure: Arrange-Act-Assert](#core-structure-arrange-act-assert)
- [Testing the Class Itself vs Testing Consumers](#testing-the-class-itself-vs-testing-consumers)
- [Helper Functions (Signature Shielding)](#helper-functions-signature-shielding)
- [State-Based vs Interaction-Based](#state-based-vs-interaction-based)
- [Sociable Tests](#sociable-tests)
- [Overlapping Tests](#overlapping-tests)
- [Testing Error Paths](#testing-error-paths)
- [Testing Sequences](#testing-sequences)
- [Testing Time-Dependent Code](#testing-time-dependent-code)
- [Testing Event-Driven Code](#testing-event-driven-code)
- [Narrow Integration Tests](#narrow-integration-tests)
- [Smoke Tests](#smoke-tests)
- [Assertion Patterns](#assertion-patterns)

## Core Structure: Arrange-Act-Assert

```javascript
it("processes payment successfully", async () => {
  // Arrange: Create Nullables with configured responses
  const gateway = PaymentGateway.createNull({ approved: true });
  const logger = Logger.createNull();
  const logOutput = logger.trackOutput();
  const service = new PaymentService(gateway, logger);

  // Act: Execute the code under test
  const result = await service.process({ amount: 100 });

  // Assert: Verify outcomes
  assert.equal(result.status, "approved");
  assert.deepEqual(logOutput.data[0], {
    level: "info",
    message: "Payment processed"
  });
});
```

## Testing the Class Itself vs Testing Consumers

`ClassA.createNull()` is the affordance for **consumers** of ClassA — code that depends on ClassA and wants to test its own behavior without spinning up the real ClassA stack.

Tests **of ClassA itself** should not call `ClassA.createNull()`. They should construct ClassA via `ClassA.create(...)` (or its constructor) and inject Nulled versions of *ClassA's dependencies* in the arrange step:

```javascript
// Test of ClassA's behavior when its ClassB dependency throws.
it("logs and returns fallback when ClassB fails", async () => {
  // Configure the dependency at its boundary
  const classB = ClassB.createNull({ throwOn: "fetch" });
  const logger = Logger.createNull();
  const logs = logger.trackOutput();

  // Real ClassA, nulled deps
  const classA = new ClassA(classB, logger);
  const result = await classA.run();

  assert.equal(result, "fallback");
  assert.equal(logs.data[0].level, "error");
});
```

This will look like duplication — `ClassA.createNull()` already wires up a nulled `ClassB` internally, and the test wires up another one. **Keep the duplication.** Pulling a `simulateBError` knob into `ClassA.createNull()` just to satisfy ClassA's *own* tests would leak a private test concern into ClassA's public configuration surface and tempt later authors to use it from consumer tests, where it doesn't belong.

The rule of thumb: every option on `ClassA.createNull()` should be motivated by a test in a *consumer* of ClassA. If only ClassA's own tests would use it, it shouldn't exist.

## Helper Functions (Signature Shielding)

Encapsulate test setup to protect against signature changes:

```javascript
describe("PaymentService", () => {
  it("approves valid payment", async () => {
    const { result, logOutput } = await processPayment({ amount: 100 });

    assert.equal(result.status, "approved");
    assert.equal(logOutput.data.length, 2);
  });

  it("rejects when gateway fails", async () => {
    const { result, logOutput } = await processPayment({
      amount: 100,
      gatewayResponse: { approved: false, reason: "insufficient funds" }
    });

    assert.equal(result.status, "rejected");
    assert.equal(result.reason, "insufficient funds");
  });

  // Helper encapsulates all setup
  async function processPayment({
    amount,
    gatewayResponse = { approved: true }
  } = {}) {
    const gateway = PaymentGateway.createNull(gatewayResponse);
    const logger = Logger.createNull();
    const logOutput = logger.trackOutput();

    const service = new PaymentService(gateway, logger);
    const result = await service.process({ amount });

    return { result, logOutput, gateway };
  }
});
```

When `PaymentService` constructor changes, only the helper updates.

## State-Based vs Interaction-Based

Nullables enable state-based testing. Verify outcomes, not method calls:

```javascript
// AVOID: Interaction-based (mock-style)
it("calls logger.info", () => {
  const logger = mock(Logger);
  service.process();
  verify(logger.info).calledWith("Processing");  // Brittle!
});

// PREFER: State-based
it("logs processing step", () => {
  const logger = Logger.createNull();
  const output = logger.trackOutput();

  service.process();

  assert.deepEqual(output.data[0].message, "Processing");
});
```

## Testing Error Paths

Configure Nullables to return errors:

```javascript
it("handles gateway timeout", async () => {
  const { result, logOutput } = await processPayment({
    gatewayResponse: { error: "TIMEOUT" }
  });

  assert.equal(result.status, "error");
  assert.equal(result.message, "Payment gateway unavailable");
  assert.equal(logOutput.data[1].level, "error");
});

it("handles network failure", async () => {
  const { result } = await processPayment({
    gatewayResponse: { networkError: true }
  });

  assert.equal(result.status, "error");
  assert.equal(result.message, "Network error, please retry");
});
```

## Testing Sequences

Use response arrays to test multi-step flows:

```javascript
it("retries failed requests", async () => {
  const http = HttpClient.createNull([
    { status: 503 },  // First: service unavailable
    { status: 503 },  // Second: still unavailable
    { status: 200, body: "success" }  // Third: success
  ]);
  const requests = http.trackRequests();

  const result = await service.fetchWithRetry("/api/data");

  assert.equal(requests.data.length, 3);
  assert.equal(result, "success");
});

it("gives up after max retries", async () => {
  const http = HttpClient.createNull([
    { status: 503 },
    { status: 503 },
    { status: 503 }
  ]);

  await assert.rejects(
    () => service.fetchWithRetry("/api/data"),
    { message: "Max retries exceeded" }
  );
});
```

## Sociable Tests

Tests naturally become "sociable" - they exercise real code through the dependency chain:

```javascript
// Controller test runs real logic, real validation
it("creates user with validated data", async () => {
  const { response, dbWrites } = await createUser({
    body: { email: "user@test.com", name: "Alice" }
  });

  assert.equal(response.status, 201);
  assert.deepEqual(dbWrites.data[0], {
    table: "users",
    data: { email: "user@test.com", name: "Alice" }
  });
});

// Only infrastructure is nulled
async function createUser({ body }) {
  const db = Database.createNull();
  const dbWrites = db.trackWrites();
  const logger = Logger.createNull();

  // Real controller, real validator, real business logic
  const controller = new UserController(db, logger);
  const response = await controller.create({ body });

  return { response, dbWrites };
}
```

## Overlapping Tests

With sociable tests, test coverage naturally overlaps. A bug in a shared dependency causes multiple test failures. This is a feature, not a bug:

- **Mocks hide bugs** - When each test mocks its dependencies, a bug in real code might not surface until production.
- **Overlapping tests surface bugs** - Multiple failures pinpoint the problem quickly: "All UserController tests failed → check UserController."
- **Refactoring is safe** - Change implementation, run tests, see what breaks.

If a change breaks many tests, check the shared code they exercise. The failing tests reveal your dependency graph.

## Testing Time-Dependent Code

Use a nulled Clock:

```javascript
it("marks items as expired after TTL", () => {
  const clock = Clock.createNull("2020-01-01T00:00:00Z");
  const cache = new Cache(clock, { ttlMs: 60000 });

  cache.set("key", "value");

  // Advance time
  clock.advance(59000);
  assert.equal(cache.get("key"), "value");  // Still valid

  clock.advance(2000);
  assert.equal(cache.get("key"), undefined);  // Expired
});
```

Clock with advanceable time:

```javascript
class Clock {
  static createNull(initialTime = "2020-01-01T00:00:00Z") {
    return new Clock(new ControllableTime(initialTime));
  }

  constructor(timeSource) {
    this._time = timeSource;
  }

  now() {
    return this._time.now();
  }

  advance(ms) {
    this._time.advance(ms);
  }
}

class ControllableTime {
  constructor(isoString) {
    this._ms = new Date(isoString).getTime();
  }

  now() {
    return new Date(this._ms).toISOString();
  }

  advance(ms) {
    this._ms += ms;
  }
}
```

## Testing Event-Driven Code

Use behavior simulation for events:

```javascript
it("broadcasts messages to other clients", () => {
  const network = Network.createNull();
  const sent = network.trackSentMessages();

  const server = new ChatServer(network);
  server.start();

  // Simulate external events
  network.simulateConnection("client-1");
  network.simulateConnection("client-2");
  network.simulateMessage("client-1", "Hello!");

  // Verify broadcast
  assert.deepEqual(sent.data, [
    { to: "client-2", message: "Hello!" }  // Sent to client-2, not client-1
  ]);
});
```

## Narrow Integration Tests

Sociable tests with Nullables can stand in for end-to-end tests **only when paired with narrow integration tests for every wrapper that has a stub**:

- **Sociable tests using nulled instances** prove your code uses its dependencies correctly — against the *stub*'s view of those dependencies.
- **Narrow integration tests** prove the stub matches reality — the wrapper actually behaves the way the stub claims when it talks to the real system.

Take either away and the chain breaks: the sociable suite could be passing against a stub that does not reflect real behavior. Every wrapper with an embedded stub needs narrow integration tests against the real dependency. Not optional.

### Avoid broad integration tests

A "narrow" integration test focuses on **one wrapper at a time**, against the dependency it directly abstracts. Broad integration tests — exercising entire flows through real systems — are slow, flaky, and duplicate what your sociable suite already covers.

Keeping integration tests narrow is mostly a question of **wrapper design**: keep them thin. Each wrapper should do just enough to talk to the external system and translate to/from your application's vocabulary. **Push application logic up, out of the wrapper.**

```javascript
// GOOD: thin wrapper — SQL execution and shape conversion only
class UserRepository {
  async save(user)         { /* INSERT/UPDATE + map row → User */ }
  async get(id)            { /* SELECT by id  + map row → User */ }
  async findByEmail(email) { /* SELECT by email + map row → User */ }
}

// BAD: workflow logic baked into the wrapper
class UserRepository {
  async createOrUpdateAndAuditAndNotify(user) {
    // multi-step decisions, audit-log writes, retries, email enqueueing, ...
  }
}
```

Complex workflows ("on conflict retry 3x; on success enqueue welcome email") belong in an application-layer class that *uses* the repository, where every permutation is covered by sociable tests using `UserRepository.createNull()`. The repository itself only needs integration tests for its handful of thin methods. See [A-Frame Architecture](architecture/a-frame.md).

### One real-instance test for every nulled-instance behavior

For every behavior you assert against the nulled instance, assert the equivalent against the real instance:

| Nulled behavior | Corresponding real-instance behavior |
|---|---|
| `HttpClient.createNull({ status: 503 })` returns a 503-shaped response | A real server returning 503 produces the same shape |
| Stub throws `ENOENT` for a missing file | Real filesystem throws `ENOENT` for a missing file |
| Nulled DB returns rows in insert order | Real DB returns rows in insert order |
| Stub's "hang" mode never resolves | Real server with no response also never resolves |

This 1:1 mapping is what prevents the stub from drifting out of step with reality. How you organize these tests across files, directories, or runners is up to your team — the skill doesn't prescribe a layout.

### Prefer a fast, local, reliable real instance

Wherever possible, use a real instance that is:

- **Fast** — well under a second
- **Local** — no external network, no shared infrastructure
- **Reliable** — deterministic, no rate limits, no third-party outages

That covers in-process HTTP servers (`http.createServer`), Dockerized Postgres/MySQL/Redis, the real filesystem in a temp dir, in-memory SQLite, and emulators like DynamoDB Local, Firebase Emulator Suite, LocalStack, and the Pub/Sub emulator. Run these alongside the rest of your test suite — the closer they sit to your nulled tests, the faster you catch drift.

### When the real dependency can't be run fast and locally

Some dependencies have no good local equivalent — third-party APIs you don't control (Stripe, Twilio, partner REST services), cloud services without an emulator, hardware. For those, run integration tests in a **separate suite** (`npm run test:integration`, a tag, a different runner config) on a **different cadence** (pre-merge, scheduled, pre-deploy) — not on every save.

You lose the every-save drift detection, so when the slower suite runs, treat any failure as a signal to re-examine the embedded stub. A sociable-tests-passing-but-integration-failing scenario is exactly the silent drift the 1:1 discipline exists to catch.

## Smoke Tests

A smoke test is one or two end-to-end tests that confirm the application boots and a critical path works. Examples: forking the actual server processes and hitting the public endpoint, or rendering the home page.

**A smoke test is not an anti-pattern.** Most well-tested codebases have one or two and that's healthy.

**A smoke test is also not required for every change.** Sociable tests with Nullables already provide overlapping coverage. Don't reach for a smoke test to prove a feature works — reach for narrow tests. Treat smoke tests as a property of the codebase (a top-level safety net that runs in CI), not as something added per feature or per PR. If a smoke test catches something the narrow tests didn't, the right response is to add a narrow test that closes the gap, not another smoke test.

## Assertion Patterns

```javascript
// Exact match
assert.deepEqual(output.data, [expected]);

// Partial match (when timestamps/IDs vary)
assert.equal(output.data.length, 1);
assert.equal(output.data[0].message, "expected");

// Ignoring dynamic fields (portable approach)
const { timestamp, ...rest } = output.data[0];
assert.deepEqual(rest, { message: "expected" });
```

**Note:** `expect.any(Number)` is Jest-specific. For portable tests, extract and ignore dynamic fields as shown above, or use a library-specific matcher.

---

For the complete pattern language, see [Testing Without Mocks](https://www.jamesshore.com/v2/projects/nullables/testing-without-mocks) by James Shore (long!).
