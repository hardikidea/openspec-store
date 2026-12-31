---
name: threat-modeling
description: >-
  Use when the user requests structured threat modeling for a software system to
  identify, prioritize, and mitigate security threats before exploitation.
license: MIT
metadata:
  category: security
  triggers: [threat modeling, STRIDE, DREAD, PASTA, attack tree, threat register, data flow diagram]
  source: awesome-ai-agent-skills
  author: awesome-ai-agent-skills
  version: 1.0.0
---

# Threat Modeling

Perform structured threat modeling for software applications, APIs, and
infrastructure. Analyze system architecture, data flows, and trust boundaries to
systematically identify potential security threats using established
methodologies such as STRIDE, DREAD, PASTA, and attack trees. Produce a
prioritized threat register with specific, actionable mitigation strategies that
development teams can integrate into their backlog.

## When to Use

- The user requests threat modeling for an application, API, or infrastructure.
- Threats must be identified and prioritized before they are exploited.
- A threat model is needed as a gate in the design review process.

## Workflow

1. **Decompose the System Architecture** — Analyze architecture diagrams, code
   repositories, infrastructure-as-code files, and deployment configurations to
   identify all components, data stores, external services, and communication
   channels. Map trust boundaries between networks, services, and user privilege
   levels. Produce a data flow diagram (DFD) showing how data moves through the
   system.

2. **Select a Threat Modeling Methodology** — Choose based on project needs. Use
   STRIDE for systematic enumeration of threat categories per component. Use
   DREAD for scoring and prioritizing known threats. Use PASTA (Process for
   Attack Simulation and Threat Analysis) for risk-centric analysis aligned with
   business objectives. Use attack trees for deep analysis of specific
   high-value targets like authentication or payment systems.

3. **Enumerate Threats** — Apply the selected methodology to each component and
   data flow in the DFD. For STRIDE, evaluate each element against all six
   threat categories: Spoofing, Tampering, Repudiation, Information Disclosure,
   Denial of Service, and Elevation of Privilege. Document each threat with a
   unique identifier, description, affected component, and the trust boundary it
   crosses.

4. **Assess Risk and Prioritize** — Score each threat using DREAD (Damage,
   Reproducibility, Exploitability, Affected Users, Discoverability) or a
   similar quantitative framework. Combine the score with business context — a
   threat to the payment service is higher priority than the same threat to an
   internal admin dashboard. Produce a ranked threat register.

5. **Define Mitigations and Security Controls** — For each high and medium
   priority threat, specify concrete mitigation strategies: architectural
   changes, code-level fixes, configuration hardening, or operational controls.
   Map mitigations to security frameworks (NIST 800-53, CIS Controls) where
   applicable. Estimate implementation effort for each mitigation.

6. **Document and Maintain the Threat Model** — Produce a living document that
   captures the DFD, threat register, risk scores, and mitigation status. Update
   the threat model whenever the architecture changes, new features are added,
   or new attack techniques emerge. Integrate threat model reviews into sprint
   planning and design review processes.

## Supported Technologies

- **Methodologies**: STRIDE, DREAD, PASTA, Attack Trees, VAST (Visual Agile
  Simple Threat modeling)
- **Diagramming**: Data Flow Diagrams (DFD), Mermaid, draw.io, Microsoft Threat
  Modeling Tool
- **Architecture Types**: Monoliths, microservices, serverless, event-driven,
  mobile backends, IoT systems
- **Infrastructure**: AWS, GCP, Azure, Kubernetes, on-premises hybrid
  environments
- **Standards Mapping**: OWASP Top 10, MITRE ATT&CK, NIST 800-53, CIS Controls

## Usage

Provide the agent with access to architecture documentation, source code,
infrastructure-as-code files, or a description of the system. Specify the
desired methodology and any compliance standards to map against. The agent
produces a complete threat model with a prioritized threat register and
mitigation plan.

**Prompt example:**

```
Perform a STRIDE threat model on our microservices architecture. The services
are defined in /infra/docker-compose.yml and the source code is in /services/.
Focus on the API gateway, authentication service, and payment service. Map
findings to OWASP Top 10.
```

## Best Practices

- Threat model early in the design phase; identifying threats before code is
  written is dramatically cheaper than discovering them in production. Include
  threat modeling as a gate in the design review process.
- Keep the model a living document; a threat model created once and never
  updated creates a false sense of security. Review and update it with every
  major architectural change or new feature.
- Involve cross-functional stakeholders; developers understand the code, ops
  understands the deployment, and product understands the business impact.
- Focus on trust boundaries; the most exploitable vulnerabilities occur where
  data crosses trust boundaries: between the user and the application, between
  services, between the application and the database.
- Use threat modeling to drive backlog items; every mitigation becomes a
  trackable work item with an owner and a deadline.
- Validate threats with testing; after identifying a threat, write a
  corresponding security test (penetration test, integration test, or DAST
  rule) that verifies the mitigation.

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

- **Microservices with shared databases** — trust boundaries are blurred; a
  vulnerability in one service can compromise data belonging to another. Model
  each service's database access as a separate trust boundary and enforce
  schema-level isolation.
- **Third-party API integrations** — external APIs introduce threats outside
  your control. Model the integration as an untrusted data source, validate all
  responses, and plan for API outages or data integrity failures.
- **Event-driven architectures** — threats include message injection, replay
  attacks, and out-of-order processing. Model the message broker as a component
  with its own trust boundary and ensure message authentication and idempotent
  processing.
- **Multi-tenant SaaS platforms** — threats include cross-tenant data leakage,
  noisy-neighbor denial of service, and tenant impersonation. Model tenant
  isolation at the network, application, and data layers separately.
- **Rapidly evolving systems** — if the architecture changes weekly, a quarterly
  threat model review is insufficient. Integrate lightweight threat assessments
  into the PR review process for changes that modify trust boundaries, add new
  data flows, or introduce new external integrations.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [security-audit] for broad posture reviews.
- See [static-application-security-testing] for source-code scanning.
- See [dynamic-application-security-testing] for running-app validation of
  identified threats.
- See [dependency-scanning] for vulnerable dependencies that feed threat models.
