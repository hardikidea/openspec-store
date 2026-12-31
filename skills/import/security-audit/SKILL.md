---
name: security-audit
description: >-
  Use when the user needs a broad, authorized security audit across application,
  infrastructure, identity, dependencies, and operations; scoped posture review
  with compliance mapping.
license: MIT
metadata:
  category: security
  triggers: [security-audit, security audit, posture review, compliance, OWASP Top 10, CWE, SOC 2, PCI-DSS]
  source: awesome-ai-agent-skills
  author: awesome-ai-agent-skills
  version: 1.0.0
---

# Security Audit

Conduct a thorough security audit across web applications, APIs, cloud
infrastructure, and backend services. Systematically examine authentication,
authorization, input validation, encryption, logging, and deployment settings.
Map findings to industry frameworks such as OWASP Top 10, CWE, and compliance
standards including SOC 2 and PCI-DSS.

## When to Use

- The user needs a scoped security posture review across multiple domains.
- The request covers more than one specialist activity (SAST, DAST, dependency
  scanning, threat modeling).
- Compliance evidence is required against SOC 2, PCI-DSS, HIPAA, or NIST.

## Workflow

1. **Gather System Information** — Collect the technology stack, architecture
   diagrams, network topology, deployment model, and third-party integrations.
   Review configuration files, environment variables, and infrastructure-as-code
   templates to build the attack surface picture.

2. **Define Audit Scope and Compliance Targets** — Establish boundaries: which
   components, environments, and data flows are in scope. Map objectives to
   SOC 2 Type II, PCI-DSS, HIPAA, or internal policy. Derive a checklist from
   OWASP Top 10 and CWE/SANS Top 25.

3. **Perform Automated Vulnerability Scanning** — Run scanners against the
   target. Use OWASP ZAP for web apps, Trivy or Grype for containers, and
   ScoutSuite or Prowler for cloud infrastructure. Aggregate raw findings.

4. **Conduct Manual Security Review** — Manually inspect authentication flows,
   session management, RBAC, input sanitization, cryptography, error handling,
   and logging. Examine source for hardcoded secrets, insecure deserialization,
   and business logic flaws that automated tools miss.

5. **Analyze and Classify Findings** — Rate severity (Critical, High, Medium,
   Low, Informational) using CVSS. Assign CWE identifiers and map to OWASP Top
   10. Evaluate exploitability, blast radius, and business impact for a
   prioritized risk ranking.

6. **Generate Audit Report with Remediation Plan** — Produce an executive
   summary, detailed findings with evidence and reproduction steps, risk
   ratings, and remediation recommendations with effort estimates. Include a
   compliance gap analysis (pass/fail) against the targeted framework.

## Supported Technologies

- **Web Frameworks**: Express.js, Django, Flask, Spring Boot, Rails, ASP.NET
- **Cloud Platforms**: AWS (IAM, S3, EC2, RDS, Lambda), GCP, Azure
- **Container & Orchestration**: Docker, Kubernetes, ECS
- **Scanning Tools**: OWASP ZAP, Prowler, ScoutSuite, Trivy, Grype, Checkov
- **Compliance Frameworks**: OWASP Top 10, CWE/SANS Top 25, SOC 2, PCI-DSS,
  HIPAA, NIST 800-53

## Usage

Provide the agent with access to application source code, infrastructure
configuration, or a target URL, plus the desired compliance scope. The agent
executes the full audit workflow and delivers a prioritized findings report.

**Prompt example:**

```
Perform a security audit of the Node.js Express application in /app. Focus on
OWASP Top 10 coverage and SOC 2 compliance. Include CWE IDs and remediation
steps for every finding.
```

## Best Practices

- Audit quarterly at minimum and after every major release or infrastructure
  change, not just annually.
- Combine automated and manual testing; manual review is essential for business
  logic flaws, authorization bypasses, and chained attacks.
- Use CWE and CVSS consistently so stakeholders can compare severity across
  audits and track remediation trends.
- Verify remediation with retesting after fixes deploy.
- Maintain an audit trail: store reports, evidence, and remediation records in
  a centralized repository.
- Scope audits to include third-party integrations (payment gateways, OAuth
  providers, SaaS APIs).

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

- **Microservices with inconsistent postures** — one service may enforce
  authentication while an internal service trusts all traffic. Audit
  inter-service communication and verify zero-trust within the private network.
- **Legacy systems without source code** — rely on black-box testing, traffic
  analysis, and configuration review; document reduced coverage explicitly.
- **Serverless and event-driven** — audit IAM execution roles, event source
  permissions, and ensure sensitive data is not logged to CloudWatch in
  plaintext.
- **Multi-tenant applications** — verify tenant isolation at the data, API, and
  infrastructure layers; test for horizontal privilege escalation between
  tenants.
- **Applications behind WAF or CDN** — scanners may only test the WAF-filtered
  surface. Where possible, also test the origin directly to find vulnerabilities
  the WAF masks.

## Cross-References

Delegate specialist activities by name. Never force-load with `@`.

- See [static-application-security-testing] for source-code scanning.
- See [dynamic-application-security-testing] for running-app probing.
- See [dependency-scanning] for dependency and supply-chain scans.
- See [threat-modeling] for pre-implementation threat modeling.
