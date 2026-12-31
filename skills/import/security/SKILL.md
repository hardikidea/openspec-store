---
name: security
description: >-
  Use when the user needs any security activity - audit, SAST, DAST, dependency
  scanning, or threat modeling - and needs to route to the right specialist
  security skill.
license: MIT
metadata:
  category: security
  triggers: [security, security audit, sast, dast, dependency scanning, threat modeling, supply chain]
  source: awesome-ai-agent-skills
  author: awesome-ai-agent-skills
  version: 1.0.0
---

# Security

Dispatcher for security skills. Route the request to the right specialist skill
based on the activity the user needs.

## Specialist Skills

| Activity | Skill | When to load |
|---|---|---|
| Broad authorized security audit | security-audit | Posture review across app, infra, identity, deps, ops; compliance mapping |
| Static source-code scanning | static-application-security-testing | SAST on source without executing the app; Semgrep, CodeQL, Bandit |
| Running-app active probing | dynamic-application-security-testing | DAST against a live web app or API; ZAP, Burp, Nuclei |
| Dependency & supply chain scan | dependency-scanning | Known vulnerabilities, SBOM, license compliance across manifests |
| Structured threat modeling | threat-modeling | STRIDE/DREAD/PASTA threat register before exploitation |

## Workflow

1. Identify the security activity the user is asking for.
2. Load the matching specialist skill above by name.
3. If the request spans multiple activities, start with security-audit and
   delegate the specialist parts to the relevant skill.

## Safety Boundaries (Applies to All Security Skills)

- Work only on systems the user owns or is explicitly authorized to assess, and
  record the approved scope before testing.
- Start with passive or read-only inspection. Obtain explicit approval before
  active scanning, exploitation, load generation, or disruptive remediation.
- Never expose secrets, extract unrelated data, weaken production controls, or
  expand beyond the approved targets.
- Preserve evidence, minimize impact, stop on instability, and provide rollback
  or containment steps for every material change.

## Cross-References

Reference specialist skills by name only. Never force-load with `@`.

- See [security-audit] for broad posture reviews.
- See [static-application-security-testing] for source-code scanning.
- See [dynamic-application-security-testing] for running-app probing.
- See [dependency-scanning] for dependency and supply-chain scans.
- See [threat-modeling] for pre-implementation threat modeling.
