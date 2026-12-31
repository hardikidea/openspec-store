---
name: dependency-updater
description: >-
  Use when dependencies need checking, updating, or auditing across Node.js,
  Python, Go, Rust, Ruby, Java, or .NET projects.
license: MIT
metadata:
  category: technique
  triggers: outdated dependencies, update packages, dependency audit, security vulnerability, package manager, lock file, taze, pip-review, cargo-audit, npm audit
---

# Dependency Updater

Smart dependency management with automatic detection and safe updates for any
language ecosystem. Scans package files, classifies updates by semver risk,
auto-applies minor/patch, prompts for major, and runs security audits.

## When to Use

- Dependencies need checking for outdated versions
- Security audit needed for vulnerabilities
- Lock file out of sync with package manifests
- Major version updates require approval before applying
- Cross-language project with mixed package managers

## Workflow

The skill follows a 7-step workflow:

```
1. DETECT PROJECT TYPE
   Scan for package files (package.json, go.mod, Cargo.toml, requirements.txt,
   pyproject.toml, Gemfile, pom.xml, build.gradle, *.csproj)

2. CHECK PREREQUISITES
   Verify required package manager and audit tools are installed

3. SCAN FOR UPDATES
   Run language-specific outdated checks; categorize by semver risk

4. AUTO-APPLY SAFE UPDATES
   Apply MINOR and PATCH updates automatically (backward compatible)

5. PROMPT FOR MAJOR UPDATES
   Ask user about each MAJOR update individually (breaking changes possible)

6. APPLY APPROVED MAJORS
   Update only packages the user explicitly approved

7. FINALIZE
   Run install command; execute security audit
```

## Update Classification

| Update Type | Semver Change | Action |
|-------------|---------------|--------|
| Fixed | Pinned (no `^`/`~`) | Skip — intentionally locked |
| PATCH | `1.2.3` → `1.2.4` | Auto-apply |
| MINOR | `1.2.3` → `1.3.0` | Auto-apply |
| MAJOR | `1.2.3` → `2.0.0` | Prompt user individually |

## Supported Ecosystems

| Language | Package File | Update Tool | Audit Tool |
|----------|--------------|-------------|------------|
| Node.js | package.json | npm/yarn/pnpm/taze | npm audit |
| Python | requirements.txt, pyproject.toml, Pipfile | pip-review | pip-audit, safety |
| Go | go.mod | go get -u | govulncheck |
| Rust | Cargo.toml | cargo update | cargo audit |
| Ruby | Gemfile | bundle update | bundler-audit |
| Java | pom.xml, build.gradle | mvn versions:* | dependency-check |
| .NET | *.csproj | dotnet outdated | dotnet list package --vulnerable |

## Rules (Anti-Rationalization)

**ALWAYS** scan before updating. Never skip the scan step.

**NEVER** auto-apply MAJOR updates without explicit user approval.

**NEVER** modify fixed/pinned versions (no `^` or `~` prefix).

**ALWAYS** update the lock file after any change.

**ALWAYS** run tests after updates to verify nothing broke.

**NEVER** ignore security alerts — triage by severity.

### Rationalization Table

| Excuse | Reality |
|--------|---------|
| "Too many packages to review" | Auto-apply handles minor/patch; only majors need review |
| "I'll update later" | Vulnerabilities don't wait; security debt compounds |
| "Tests pass, updates are safe" | Tests may not cover dependency behavior changes |
| "It's just a patch" | Patches can introduce regressions; always test after |
| "Lock file is fine" | Lock files drift; manifests and lock must stay in sync |

## Red Flags — STOP

- Updating MAJOR versions without user approval
- Skipping security audit after updates
- Committing package changes without updating lock file
- Ignoring critical/high vulnerability alerts
- Updating pinned/fixed dependencies

All mean: Stop. Revert. Follow the 7-step workflow.

## Escape Hatch

**When NOT to run dependency updates:**

- Mid-release-candidate freeze (no dependency changes allowed)
- Dependency-locked compliance environment (versions mandated)
- Air-gapped or offline environment (no registry access)
- Emergent production incident (focus on mitigation first)

**Everything else**: Run the dependency updater. No exceptions.

## References

- [Update Classification](references/update-classification.md)
- [Ecosystem Tools](references/ecosystem-tools.md)
- [Security Audit Guide](references/security-audit.md)
