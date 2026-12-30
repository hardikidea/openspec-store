# Configurable Responses

Configurable Responses control what your Nullable returns. They let tests specify external system behavior at the caller's abstraction level.

## Contents

- [Basic Patterns](#basic-patterns)
- [Implementation: ConfigurableResponses Helper](#implementation-configurableresponses-helper)
- [Using ConfigurableResponses in a Wrapper](#using-configurableresponses-in-a-wrapper)
- [Abstraction Level](#abstraction-level)
- [Producer-Reachable Responses](#producer-reachable-responses)
- [Error Simulation](#error-simulation)
- [Hanging/Timeout Simulation](#hangingtimeout-simulation)
- [Multiple Response Types](#multiple-response-types)

## Basic Patterns

### Single Response (Repeats Forever)

```javascript
const clock = Clock.createNull("2020-01-01T00:00:00Z");

clock.now();  // "2020-01-01T00:00:00Z"
clock.now();  // "2020-01-01T00:00:00Z" (same)
clock.now();  // "2020-01-01T00:00:00Z" (same)
```

### Response Sequence (Exhaustible)

```javascript
const idGenerator = IdGenerator.createNull(["id-1", "id-2", "id-3"]);

idGenerator.next();  // "id-1"
idGenerator.next();  // "id-2"
idGenerator.next();  // "id-3"
idGenerator.next();  // throws Error("No more configured responses")
```

### Named Responses (For Different Endpoints)

```javascript
const http = HttpClient.createNull({
  "/users": { status: 200, body: '[{"name":"Alice"}]' },
  "/orders": { status: 200, body: '[]' }
});

await http.get("/users");   // Returns users response
await http.get("/orders");  // Returns orders response
```

## Implementation: ConfigurableResponses Helper

```javascript
export class ConfigurableResponses {
  static create(responses, name = "ConfigurableResponses") {
    if (!Array.isArray(responses)) {
      return new RepeatingResponse(responses);
    }
    return new SequenceResponse(responses, name);
  }

  static mapObject(responsesByKey, name) {
    const result = {};
    for (const [key, responses] of Object.entries(responsesByKey)) {
      result[key] = ConfigurableResponses.create(responses, `${name}[${key}]`);
    }
    return result;
  }
}

class RepeatingResponse {
  constructor(response) {
    this._response = response;
  }

  next() {
    return this._response;
  }
}

class SequenceResponse {
  constructor(responses, name) {
    this._responses = [...responses];
    this._name = name;
    this._index = 0;
  }

  next() {
    if (this._index >= this._responses.length) {
      throw new Error(`${this._name}: No more responses (exhausted ${this._responses.length})`);
    }
    return this._responses[this._index++];
  }
}
```

## Using ConfigurableResponses in a Wrapper

```javascript
class DieRoller {
  static create() {
    return new DieRoller(Math.random);
  }

  static createNull(rolls = [1]) {
    const responses = ConfigurableResponses.create(rolls, "DieRoller");
    return new DieRoller(() => (responses.next() - 1) / 6);
  }

  constructor(randomFn) {
    this._random = randomFn;
  }

  roll() {
    return Math.floor(this._random() * 6) + 1;
  }
}
```

Test:

```javascript
it("returns configured rolls", () => {
  const die = DieRoller.createNull([3, 5, 1]);

  assert.equal(die.roll(), 3);
  assert.equal(die.roll(), 5);
  assert.equal(die.roll(), 1);
});
```

## Abstraction Level

Define responses at **the consumer's abstraction level for the class you're configuring** — i.e., the same vocabulary the consumer uses when they call your wrapper's normal methods. The right level depends on what the wrapper abstracts.

### Worked example: a two-link dependency chain

The two sub-sections below are deliberately paired. They show a single dependency chain — `LoginClient → HttpClient` — where **both classes are Nullable but implement `createNull()` at different abstraction levels** because their consumers see different vocabularies.

This is the normal shape of a Nullable dependency chain: every link has its own `createNull()`, and each one matches *its own consumer's* view, not the link below it. A high-level wrapper's `createNull()` typically composes the lower-level wrapper's `createNull()` internally (see [Wrapper Composition](infrastructure-wrappers.md#wrapper-composition-fake-it-once-you-make-it)) — but it does so by *translating* domain inputs down into the lower level's vocabulary, not by exposing the lower level's vocabulary upward.

#### High-level wrapper: `LoginClient` (wraps `HttpClient`)

Consumers of `LoginClient` call `loginClient.getUserInfo(token)` and think in terms of users, emails, and verification — not HTTP. So `createNull()` accepts that domain vocabulary:

```javascript
// BAD: HTTP-level details leak past LoginClient's abstraction
LoginClient.createNull({
  response: {
    status: 200,
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ email: "user@test.com", email_verified: true })
  }
});

// GOOD: Domain-level abstraction
LoginClient.createNull({
  email: "user@test.com",
  verified: true
});
```

`LoginClient.createNull()` translates internally to the HTTP layer:

```javascript
class LoginClient {
  static createNull({ email = "null@test.com", verified = true } = {}) {
    const httpResponse = {
      status: 200,
      body: JSON.stringify({ email, email_verified: verified })
    };
    return new LoginClient(
      HttpClient.createNull({ "/userinfo": httpResponse })
    );
  }
}
```

#### Low-level wrapper: `HttpClient` (wraps Node's `http` module)

Now look at the layer below. Consumers of `HttpClient` (including `LoginClient` itself) *do* think in HTTP — they call `httpClient.request({ method, path, ... })` and read `{ status, headers, body }`. HTTP **is** the consumer's abstraction at this level, so HTTP-level config is correct:

```javascript
// GOOD: HTTP-level config is right for HttpClient — it matches its consumer's vocabulary
HttpClient.createNull({
  "/users": { status: 200, body: '[{"name":"Alice"}]' },
  "/orders": { status: 503 }
});
```

#### Why the same shape is wrong above and right here

The same `{ status, body }` shape would be **wrong** inside `LoginClient.createNull()` (because `LoginClient`'s consumers don't speak HTTP) and **right** inside `HttpClient.createNull()` (because `HttpClient`'s consumers do). That's the whole point of the pairing: the rule is "match the consumer's vocabulary for *this* class," not "always go domain-level" and not "always go infrastructure-level."

When `LoginClient.createNull()` is called, it accepts `{ email, verified }` and internally translates that into the HTTP shape that `HttpClient.createNull()` expects — and `HttpClient.createNull()` then translates *that* into the `node:http` stub's behavior. Each link translates one level down. None of them exposes the level below.

> **Why this matters: refactor-safe consumer tests.** This per-level encapsulation is one of the most concrete advantages of Nullables over mocking libraries. A test that uses `LoginClient.createNull({ email, verified })` only asserts in domain terms; it does not know or care that `LoginClient` happens to call `HttpClient` underneath. You can:
>
> - Switch `HttpClient` for a different HTTP library.
> - Change which Auth0 endpoint `LoginClient` hits, or its request/response shape.
> - Inline `LoginClient`'s call into two HTTP requests instead of one.
> - Swap Auth0 for a different identity provider entirely.
>
> ...and **none of `LoginClient`'s consumer tests need to change**, because none of them ever spoke HTTP. With mocks, each of those refactors would invalidate every test that mocked `HttpClient.request(...)` with specific arguments — even when the externally visible behavior of `LoginClient` is unchanged. The abstraction boundary is what gives you the freedom to refactor; the encapsulation at each `createNull()` is what enforces that boundary in your tests.

## Producer-Reachable Responses

A configured response must be a value the **real producer on the other side of that edge could actually emit on that code path**. A Nullable is still the production collaborator with only its external edge stubbed, so the stubbed value has to be one the real edge could return. Configuring an impossible value is a **false pass**: the test goes green against data production will never see, and the bug it was meant to catch ships.

This is why response keys and shapes are worth checking mechanically rather than by eye. A stubbed database row carrying a column the real query never selects, or an LLM response keyed on the raw request the caller passed rather than the transformed params the wrapper actually sends, both look plausible in the test and are unreachable in production.

Before configuring any response, ask: *can the real thing on the other side of this edge produce this?* If not, the fix is one of:

- Implement the producer, so the value becomes reachable.
- Remove the consumer field or branch that reads the impossible value.
- Rarely, name the test explicitly as a downstream defensive-contract test, so the next reader knows it exercises an unreachable input on purpose.

Note the difference from [Abstraction Level](#abstraction-level) above: that rule governs *which vocabulary* a response is expressed in; this one governs whether the value is one the real edge could produce at all. A response can be at exactly the right abstraction level and still be impossible.

## Error Simulation

Include error cases in your configurable responses:

```javascript
class ApiClient {
  static createNull(responses = [{}]) {
    return new ApiClient(new StubbedHttp(responses));
  }
}

// Usage
const api = ApiClient.createNull([
  { status: 200, body: "success" },     // First call succeeds
  { status: 500, body: "server error" }, // Second fails
  { error: "ECONNREFUSED" }              // Third: network error
]);
```

## Hanging/Timeout Simulation

For async operations, support simulating slow or hanging requests:

```javascript
class HttpClient {
  static createNull(responses) {
    return new HttpClient(new StubbedHttp(responses));
  }
}

class StubbedHttp {
  constructor(responses) {
    this._responses = ConfigurableResponses.create(responses, "HTTP");
  }

  request(options) {
    const response = this._responses.next();

    if (response.hang) {
      // Return a promise that never resolves
      return { promise: new Promise(() => {}), cancel: () => {} };
    }

    return {
      promise: Promise.resolve(response),
      cancel: () => {}
    };
  }
}
```

Test timeout handling:

```javascript
it("cancels request on timeout", async () => {
  const http = HttpClient.createNull([{ hang: true }]);

  const { promise, cancel } = http.request("/slow");
  setTimeout(cancel, 100);

  await assert.rejects(promise, { message: "Request cancelled" });
});
```

## Multiple Response Types

When a wrapper has different response types, use separate parameters:

```javascript
class Database {
  static createNull({
    queryResults = [],
    insertIds = [1],
    errors = []
  } = {}) {
    return new Database(new StubbedDb(queryResults, insertIds, errors));
  }
}

// Usage
const db = Database.createNull({
  queryResults: [
    [{ id: 1, name: "Alice" }],
    []  // Empty result for second query
  ],
  insertIds: [42, 43]
});
```
