---
name: dynamic-application-security-testing
description: >-
  Use when the user requests dynamic application security testing or wants
  active probing and fuzzing against a running web application or API.
license: MIT
metadata:
  category: security
  triggers: [dast, dynamic scanning, zap, burp, nuclei, nikto, active scanning, fuzzing, running app]
  source: awesome-ai-agent-skills
  author: awesome-ai-agent-skills
  version: 1.0.0
---

# Dynamic Application Security Testing

Perform Dynamic Application Security Testing (DAST) against running web
applications and APIs. Unlike static analysis, DAST interacts with the
application at runtime — sending crafted HTTP requests, fuzzing input
parameters, and analyzing responses to detect vulnerabilities such as SQL
injection, cross-site scripting, server misconfigurations, broken
authentication, and insecure API endpoints. Configure scan profiles, handle
authenticated scanning, interpret results, and produce actionable remediation
reports.

## When to Use

- The user requests DAST or active scanning against a running application.
- The target is a live web app, SPA, REST API, or GraphQL API.
- Runtime vulnerabilities (misconfigurations, deployment errors) must be found
  that SAST cannot reach.

## Workflow

1. **Define Target Scope and Scan Policy** — Specify the target URL, application
   type (traditional web app, SPA, REST API, GraphQL), and scan boundaries.
   Define which paths and domains are in scope. Select a scan policy:
   passive-only, active, or API-specific.

2. **Configure Authentication** — For apps behind a login, configure the
   scanner with credentials or session tokens. Set up form-based authentication
   (login URL, username/password fields, logged-in indicator). For API testing,
   configure Bearer tokens, API keys, or OAuth flows to reach authenticated
   endpoints.

3. **Execute the DAST Scan** — Launch the scan using OWASP ZAP, Burp Suite, or
   Nuclei. The scanner spiders the application to discover endpoints, then
   actively probes each with attack payloads. Monitor progress and resource
   consumption to avoid overwhelming the target.

4. **Analyze and Classify Findings** — Review results and classify each finding
   by vulnerability type, severity (CVSS), confidence level, and affected URL.
   Filter informational noise and false positives by verifying the reported
   response demonstrates the vulnerability.

5. **Generate Remediation Report** — Produce a structured report containing each
   finding with vulnerable URL, HTTP request/response evidence, severity rating,
   CWE identifier, OWASP category mapping, and remediation guidance. Export in
   HTML, JSON, or SARIF.

6. **Schedule Recurring Scans** — Configure scans to run on a regular schedule
   (e.g., nightly against staging) or trigger on deployment to QA. Compare
   results across runs to track remediation progress and detect new
   vulnerabilities.

## Supported Technologies

- **DAST Tools**: OWASP ZAP, Burp Suite Professional/Enterprise, Nuclei, Nikto,
  Arachni
- **Target Types**: Traditional web apps, SPAs (React, Angular, Vue), REST APIs,
  GraphQL APIs, WebSocket endpoints
- **Authentication**: Form-based login, HTTP Basic/Digest, Bearer tokens, API
  keys, OAuth 2.0 flows
- **Output Formats**: HTML report, JSON, XML, SARIF, Markdown
- **CI/CD Integration**: GitHub Actions, GitLab CI, Jenkins, Azure Pipelines

## Usage

Provide the agent with the target URL, authentication credentials if needed, and
the desired scan depth. The agent configures the scanner, executes the test, and
delivers a prioritized findings report.

**Prompt example:**

```
Run a DAST scan against our staging application at
https://staging.example.com. Use OWASP ZAP with the login form at /login
(username: testuser, password: Test@1234). Scan all API endpoints under
/api/v2 and generate an HTML report.
```

## Best Practices

- Scan staging, never production; DAST actively sends attack payloads that can
  corrupt data, trigger alerts, or cause downtime.
- Combine passive and active scanning; start with a passive spider, then run
  active scans on discovered endpoints.
- Configure authentication correctly; an unauthenticated scan only tests the
  login page and public endpoints.
- Set scan scope boundaries explicitly; without them the scanner may follow
  links to third-party sites, CDNs, or payment providers.
- Compare scan baselines over time to reveal newly introduced vulnerabilities
  and confirm fixes.
- Pair DAST with SAST; DAST finds runtime issues SAST misses, SAST catches
  code-level flaws DAST cannot reach.

## Safety Boundaries

- Work only on systems the user owns or is explicitly authorized to assess, and
  record the approved scope before testing.
- Start with passive or read-only inspection. Obtain explicit approval before
  active scanning, exploitation, load generation, or disruptive remediation.
- Never expose secrets, extract unrelated data, weaken production controls, or
  expand beyond the approved targets.
- Preserve evidence, minimize impact, stop on instability, and provide rollback
  or containment steps for every material change.

## Edge Cases

- **Single Page Applications with client-side routing** — traditional spiders
  cannot discover React/Angular/Vue routes; use ZAP's AJAX Spider or a
  headless-browser crawler.
- **API-only applications with no UI** — import an OpenAPI/Swagger spec or
  Postman collection into the scanner to define endpoints, parameters, and
  request formats.
- **Rate-limited or WAF-protected targets** — throttle scan rate, allowlist the
  scanner IP in the WAF, or test the origin server directly.
- **WebSocket and real-time endpoints** — most DAST tools focus on HTTP;
  WebSocket connections require specialized tooling or manual testing.
- **Stateful multi-step workflows** — checkout, password reset, or MFA flows
  require the scanner to follow a specific sequence; define scan sequences or
  use recorded macros.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [static-application-security-testing] for source-code scanning.
- See [security-audit] for broad posture reviews.
