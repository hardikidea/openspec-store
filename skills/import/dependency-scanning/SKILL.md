---
name: dependency-scanning
description: >-
  Use when the user requests scanning project dependencies for known
  vulnerabilities, generating software bills of materials, or enforcing license
  compliance across the software supply chain.
license: MIT
metadata:
  category: security
  triggers: [dependency scanning, supply chain, snyk, npm audit, pip-audit, SBOM, CVE, license compliance, CycloneDX, SPDX]
  source: awesome-ai-agent-skills
  author: awesome-ai-agent-skills
  version: 1.0.0
---

# Dependency Scanning

Analyze a project's direct and transitive dependencies for known security
vulnerabilities, outdated packages, and license compliance issues. Parse
manifest and lock files, query vulnerability databases (NVD, GitHub Advisory,
OSV), produce structured reports with CVE identifiers and remediation guidance,
and generate a Software Bill of Materials (SBOM) in standard formats.

## When to Use

- The user requests dependency scanning or supply-chain security analysis.
- Known vulnerabilities in direct or transitive dependencies must be found.
- An SBOM or license-compliance report is required for a release.

## Workflow

1. **Detect Package Ecosystem and Manifest Files** — Identify the language
   ecosystem by locating dependency manifests: `package.json` and
   `package-lock.json` (Node.js), `requirements.txt` and `Pipfile.lock`
   (Python), `pom.xml` or `build.gradle` (Java), `go.sum` (Go), or
   `Gemfile.lock` (Ruby). Detect monorepo structures with multiple manifests.

2. **Resolve the Full Dependency Tree** — Parse lock files to build the
   complete dependency graph including transitive dependencies. Identify
   dependency depth, shared sub-dependencies, and version constraints. Flag
   phantom dependencies used in code but missing from the manifest.

3. **Scan Against Vulnerability Databases** — Query the National Vulnerability
   Database (NVD), GitHub Advisory Database, and OSV for each resolved package
   and version. Match results by CPE or PURL identifier. Record CVE IDs, CVSS
   scores, severity levels, affected version ranges, and fixed versions.

4. **Assess License Compliance** — Extract the declared license for each
   dependency and compare it against the project's license policy. Flag copyleft
   licenses (GPL, AGPL) in proprietary projects, identify packages with no
   declared license, and detect license conflicts between direct and transitive
   dependencies.

5. **Generate SBOM and Vulnerability Report** — Produce an SBOM in CycloneDX or
   SPDX format. Generate a vulnerability report sorted by severity, including
   CVE identifiers, affected dependency paths, available fix versions, and
   whether the vulnerable code path is reachable.

6. **Recommend and Apply Fixes** — Suggest the minimum version upgrades required
   to resolve vulnerabilities without breaking changes. Where possible, generate
   updated manifest and lock files automatically. Flag cases where no fix is
   available and suggest alternative packages or workarounds.

## Supported Technologies

- **Node.js**: npm audit, yarn audit, Snyk, Dependabot
- **Python**: pip-audit, Safety, Snyk, Dependabot
- **Java**: OWASP Dependency-Check, Snyk, Maven Enforcer Plugin
- **Go**: govulncheck, Nancy, Snyk
- **Containers**: Trivy, Grype (scan OS packages and application dependencies
  inside images)
- **SBOM Formats**: CycloneDX (JSON/XML), SPDX (JSON/Tag-Value)
- **CI/CD Integration**: GitHub Actions, GitLab CI, Jenkins, CircleCI

## Usage

Provide the agent with the path to a project directory or a specific manifest
file. Optionally specify a license policy or target compliance standard. The
agent performs a full scan and delivers a prioritized vulnerability report.

**Prompt example:**

```
Scan the Node.js project in /app for dependency vulnerabilities. Generate a
CycloneDX SBOM and flag any GPL-licensed transitive dependencies.
```

## Best Practices

- Scan on every CI build so new vulnerabilities are caught before code is
  merged, not after deployment.
- Pin dependencies and use lock files so the exact versions scanned in CI match
  production.
- Monitor transitive dependencies; over 80% of vulnerabilities in typical
  projects come from transitive dependencies. Always resolve and scan the full
  tree.
- Automate update PRs using Dependabot, Renovate, or Snyk when fix versions
  become available.
- Maintain a license allow-list (e.g., MIT, Apache-2.0, BSD) and block builds
  that introduce disallowed licenses.
- Generate SBOMs for every release and store alongside release artifacts.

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

- **Vulnerabilities with no available fix** — assess whether the vulnerable code
  path is reachable; if so, replace the dependency or apply a local patch.
- **Monorepos with mixed ecosystems** — scan each ecosystem independently and
  produce a unified report.
- **Private registries and internal packages** — packages on private registries
  do not appear in public vulnerability databases; maintain a private advisory
  feed or scan with tools like Trivy that support custom data sources.
- **Version conflicts from overrides** — forcing a transitive dependency
  newer via npm `overrides` or pip `constraints` can introduce runtime
  incompatibilities; always run the test suite after automated fixes.
- **Archived or unmaintained dependencies** — a package may have no known CVEs
  but no active maintainer; treat unmaintained packages as supply chain risk and
  plan migration.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [security-audit] for broad posture reviews.
- See [static-application-security-testing] for source-code scanning.
