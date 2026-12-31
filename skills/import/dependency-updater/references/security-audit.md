---
description: >-
  Security audit procedure: triage by severity, response times, and remediation
  steps for dependency vulnerabilities.
metadata:
  tags: [security, audit, vulnerability, severity, remediation]
---

# Security Audit Guide

Security vulnerabilities in dependencies are triaged by severity with defined
response times and remediation steps.

## Severity Levels

| Severity | Response Time | Action |
|----------|---------------|--------|
| Critical | Immediately | Fix within hours; block deploy |
| High | 24 hours | Fix within 1 day; prioritize |
| Moderate | 1 week | Fix in next release cycle |
| Low | Next release | Fix during normal maintenance |

## Audit Workflow

```
1. Run ecosystem audit tool (npm audit, pip-audit, cargo audit, etc.)
2. Parse output for vulnerabilities by severity
3. For Critical/High: fix immediately, do not deploy until resolved
4. For Moderate: schedule fix in next release
5. For Low: track in backlog, fix during maintenance
6. After applying fixes, re-run audit to confirm resolved
7. Commit lock file changes
```

## Remediation Steps

1. Identify vulnerable package and version
2. Check if a patched version exists
3. Apply update per classification (auto for patch/minor, prompt for major)
4. If no patch available: find alternative package or implement workaround
5. Re-run audit to confirm vulnerability resolved
6. Run tests to verify application still works
7. Commit lock file and any code changes

## False Positives

Some audit tools flag vulnerabilities that don't apply to your usage (e.g.,
dev-only dependencies, unreachable code paths). Document false positives with
rationale and skip accordingly.
