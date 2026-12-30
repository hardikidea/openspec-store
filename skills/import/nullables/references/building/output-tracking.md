# Output Tracking

Output Tracking observes what your code writes to external systems without performing real I/O. It answers: "What did my code do?" rather than "Did my code call this method?"

**Critical:** Output Tracking is production code that works on **both real and Nulled instances**. The `OutputListener` is wired up in the constructor unconditionally, so `trackOutput()`/`trackRequests()` is part of the wrapper's public API regardless of how it was created. Real-world uses include audit logging, dry-run observation, debug taps, and operational telemetry.

```javascript
// Works on a real, production-bound logger:
const log = Log.create();
const audit = log.trackOutput();
// ... later, ship `audit.data` to a SIEM, or render it in an admin UI.
```

If your `trackXxx()` only worked when the object was Nulled, it would just be a test double — which defeats the point of Nullables.

## Contents

- [The OutputListener Utility](#the-outputlistener-utility)
- [Using OutputListener in Wrappers](#using-outputlistener-in-wrappers)
- [Usage in Tests](#usage-in-tests)
- [Track at the Right Level](#track-at-the-right-level)
- [Output Tracking vs Spies](#output-tracking-vs-spies)
- [Multiple Trackers](#multiple-trackers)
- [Testing Sequences](#testing-sequences)
- [Combining with Configurable Responses](#combining-with-configurable-responses)

## The OutputListener Utility

Extract tracking logic into a reusable utility (recommended for all projects):

```javascript
import { EventEmitter } from "node:events";

export class OutputListener {
  static create() {
    return new OutputListener();
  }

  constructor() {
    this._emitter = new EventEmitter();
  }

  emit(data) {
    this._emitter.emit("output", data);
  }

  trackOutput() {
    return new OutputTracker(this._emitter);
  }
}

class OutputTracker {
  constructor(emitter) {
    this._emitter = emitter;
    this._data = [];
    this._listener = (item) => this._data.push(item);
    this._emitter.on("output", this._listener);
  }

  get data() {
    return this._data;
  }

  clear() {
    const result = [...this._data];
    this._data.length = 0;
    return result;
  }

  stop() {
    this._emitter.off("output", this._listener);
  }
}
```

## Using OutputListener in Wrappers

```javascript
import { OutputListener } from "./output_listener.js";

class Logger {
  static create() {
    return new Logger(process.stdout);
  }

  static createNull() {
    return new Logger({ write() {} });
  }

  constructor(stdout) {
    this._stdout = stdout;
    this._listener = new OutputListener();
  }

  info(message) {
    const entry = { level: "info", message, timestamp: Date.now() };
    this._stdout.write(JSON.stringify(entry) + "\n");
    this._listener.emit(entry);
  }

  error(message, error) {
    const entry = { level: "error", message, error: error?.message };
    this._stdout.write(JSON.stringify(entry) + "\n");
    this._listener.emit(entry);
  }

  trackOutput() {
    return this._listener.trackOutput();
  }
}
```

## Usage in Tests

```javascript
it("logs successful operations", async () => {
  const logger = Logger.createNull();
  const output = logger.trackOutput();

  const service = new PaymentService(logger);
  await service.processPayment({ amount: 100 });

  assert.deepEqual(output.data, [
    { level: "info", message: "Processing payment" },
    { level: "info", message: "Payment successful" }
  ]);
});

it("logs errors on failure", async () => {
  const logger = Logger.createNull();
  const output = logger.trackOutput();
  const paymentGateway = PaymentGateway.createNull({ error: "Card declined" });

  const service = new PaymentService(logger, paymentGateway);
  await service.processPayment({ amount: 100 });

  assert.deepEqual(output.data[1], {
    level: "error",
    message: "Payment failed",
    error: "Card declined"
  });
});
```

## Track at the Right Level

Track behavioral-level information, not implementation details:

```javascript
// BAD: Tracking raw bytes
this._emitter.emit("output", buffer);

// GOOD: Tracking meaningful data
this._emitter.emit("output", {
  type: "http_request",
  method: "POST",
  path: "/api/users",
  body: { name: "Alice" }
});
```

## Output Tracking vs Spies

These look similar but record different things:

- **Spies** record *function calls* — which method was invoked, with what arguments. Tests assert on the call shape, which couples them to implementation.
- **Output Trackers** record *behavior* — the meaningful action the code performed, expressed as data. Tests assert on what happened, not which function was used to make it happen.

Emit semantically meaningful objects, not raw call signatures:

```javascript
// BAD: records the function call
this._listener.emit({ method: "writeOutput", args: [text] });

// GOOD: records the action
this._listener.emit({ type: "stdout_line", text });
```

This is why refactoring a wrapper internally (renaming a method, splitting a call into two) doesn't break tests that use Output Tracking — the recorded behavior is unchanged.

## Multiple Trackers

Sometimes you need separate trackers for different concerns:

```javascript
import { OutputListener } from "./output_listener.js";

class HttpClient {
  constructor(http) {
    this._http = http;
    this._requestListener = new OutputListener();
    this._responseListener = new OutputListener();
  }

  async request(options) {
    this._requestListener.emit(options);
    const response = await this._http.request(options);
    this._responseListener.emit(response);
    return response;
  }

  trackRequests() {
    return this._requestListener.trackOutput();
  }

  trackResponses() {
    return this._responseListener.trackOutput();
  }
}
```

## Testing Sequences

Output tracking naturally captures sequences:

```javascript
it("processes items in order", async () => {
  const db = Database.createNull();
  const writes = db.trackWrites();

  await batchProcessor.process(["a", "b", "c"]);

  assert.deepEqual(writes.data.map(w => w.id), ["a", "b", "c"]);
});
```

## Combining with Configurable Responses

Often you track outputs while also configuring inputs:

```javascript
it("retries on failure then succeeds", async () => {
  const api = ApiClient.createNull([
    { error: "timeout" },
    { error: "timeout" },
    { response: { success: true } }
  ]);
  const requests = api.trackRequests();

  const result = await service.fetchWithRetry();

  assert.equal(requests.data.length, 3);  // Verify retry count
  assert.deepEqual(result, { success: true });
});
```
