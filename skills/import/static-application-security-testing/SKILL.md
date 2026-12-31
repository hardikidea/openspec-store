---
name: static-application-security-testing
description: >-
  Use when the user requests static application security testing or provides
  source code to scan for vulnerabilities without executing the application.
license: MIT
metadata:
  category: security
  triggers: [sast, static analysis, source code scan, semgrep, codeql, bandit, njsscan, CI scanning, OWASP]
  source: awesome-ai-agent-skills
  author: awesome-ai-agent-skills
  version: 1.0.0
---

# Static Application Security Testing

Perform Static Application Security Testing (SAST) on source code repositories
to detect security vulnerabilities without executing the application. Select
analysis tools based on the project's language, run scans with relevant rule
sets, triage findings to separate true positives from false positives, and
integrate results into CI/CD pipelines. SAST catches SQL injection, XSS,
hardcoded secrets, insecure deserialization, and cryptographic misuse early in
the development lifecycle.

## When to Use

- The user requests SAST or static analysis of a codebase.
- Source code is available and should be scanned without executing the app.
- Security findings must be integrated into CI/CD as a required check.

## Workflow

1. **Detect Languages and Frameworks** — Analyze the repository to determine
   primary languages (Python, JavaScript, Java, Go, C#, etc.) and frameworks.
   Check for existing tool configurations like `.semgrep.yml`, CodeQL query
   packs, or `.bandit` config files.

2. **Select and Configure SAST Tools** — Choose tools for the detected stack.
   Use Semgrep for multi-language pattern matching, CodeQL for deep semantic
   analysis, Bandit for Python, and ESLint security plugins for
   JavaScript/TypeScript. Load built-in security rule sets and project-specific
   custom rules.

3. **Execute Static Analysis** — Run the selected tools against the codebase.
   Capture findings: vulnerability type, affected file and line, severity, CWE
   identifier, and description. Parallelize scans across multiple tools for
   large codebases.

4. **Triage and Deduplicate Findings** — Merge results from multiple tools,
   remove duplicates, and classify each as true positive, false positive, or
   needs-review. Use contextual analysis (e.g., whether a flagged SQL string
   reaches a database driver) to reduce noise.

5. **Generate Report with Fix Suggestions** — Produce a structured findings
   report grouped by severity and category. Include the vulnerable code snippet,
   risk explanation, suggested fix with corrected code, and references to
   relevant CWE entries and OWASP categories.

6. **Integrate into CI Pipeline** — Configure the scan to run on every pull
   request or push to protected branches. Set quality gates that block merges
   when critical or high-severity findings are introduced. Output in SARIF
   format for GitHub Code Scanning, GitLab SAST, or SonarQube.

## Supported Technologies

- **Multi-language**: Semgrep (Python, JS/TS, Java, Go, Ruby, C#, PHP, Kotlin,
  Rust)
- **Deep Semantic Analysis**: CodeQL (Java, JavaScript, Python, C/C++, C#,
  Go, Ruby)
- **Python**: Bandit, Pylint security checkers
- **JavaScript/TypeScript**: ESLint (eslint-plugin-security,
  eslint-plugin-no-secrets), njsscan
- **Java**: SpotBugs with Find Security Bugs plugin, PMD
- **Output Formats**: SARIF, JSON, JUnit XML, Markdown
- **CI Platforms**: GitHub Actions, GitLab CI, Jenkins, Azure DevOps

## Usage

Provide the agent with the path to a source code repository. Optionally specify
target languages, custom rule files, or a CI platform for pipeline integration.
The agent runs the appropriate SAST tools and delivers a prioritized findings
report.

**Prompt example:**

```
Run SAST on the Python application in /app using Semgrep and Bandit. Flag any
SQL injection, hardcoded secrets, and insecure deserialization. Output results
in SARIF format for GitHub Code Scanning.
```

## Best Practices

- Shift left — scan on every pull request; catching vulnerabilities during code
  review is 10-100x cheaper than finding them in production.
- Tune rules to reduce false positives; start with a curated rule set (e.g.,
  Semgrep `p/owasp-top-ten`) and add suppressions for confirmed false positives.
- Layer multiple tools; no single SAST tool catches everything. Combine
  pattern-based (Semgrep) with semantic analysis (CodeQL).
- Create custom rules for your codebase to enforce internal security patterns.
- Use SARIF for unified reporting across GitHub, GitLab, Azure DevOps, SonarQube.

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

- **Generated or vendored code** — exclude auto-generated protobuf stubs,
  vendored dependencies, and migration files using `.semgrepignore` or CodeQL
  path filters.
- **Template languages and DSLs** — Jinja2, ERB, JSX may not be fully parsed by
  all SAST tools; use tool-specific plugins or supplementary scanners.
- **False positives in test code** — test files often contain intentionally
  insecure patterns; configure separate rule sets or severity thresholds for
  test directories.
- **Large monorepos** — use incremental analysis, scan changed files on PRs, and
  run full scans nightly.
- **Secrets in historical commits** — SAST scans the working tree, not Git
  history. Pair SAST with secret scanning (Gitleaks, TruffleHog).

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [dependency-scanning] for vulnerable third-party packages.
- See [security-audit] for broad posture reviews.
