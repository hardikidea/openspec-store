---
description: >-
  Recommended update and audit tools per language ecosystem with install
  commands and usage notes.
metadata:
  tags: [tools, ecosystem, nodejs, python, go, rust, ruby, java, dotnet]
---

# Ecosystem Tools

Recommended tools for detecting, updating, and auditing dependencies in each
language ecosystem.

## Node.js

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | taze | `npm i -g taze` | `taze` |
| Security audit | npm audit | Built-in | `npm audit` |
| Lock file | package-lock.json | N/A | `npm install` |

## Python

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | pip-review | `pip install pip-review` | `pip-review` |
| Security audit | pip-audit | `pip install pip-audit` | `pip-audit` |
| Alternative | safety | `pip install safety` | `safety check` |
| Lock file | requirements.txt / uv.lock | N/A | `pip install -r` or `uv sync` |

## Go

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | go get | Built-in | `go get -u ./...` |
| Security audit | govulncheck | `go install .../govulncheck@latest` | `govulncheck ./...` |
| Lock file | go.sum | N/A | `go mod tidy` |

## Rust

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | cargo-update | `cargo install cargo-edit` | `cargo upgrade` |
| Security audit | cargo-audit | `cargo install cargo-audit` | `cargo audit` |
| Lock file | Cargo.lock | N/A | `cargo update` |

## Ruby

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | bundler | Built-in | `bundle outdated` |
| Security audit | bundler-audit | `gem install bundler-audit` | `bundle audit` |
| Lock file | Gemfile.lock | N/A | `bundle install` |

## Java

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | Maven Versions plugin | Built-in | `mvn versions:display-dependency-updates` |
| Security audit | OWASP Dependency-Check | Plugin | `mvn dependency-check:check` |
| Lock file | pom.xml | N/A | `mvn install` |

## .NET

| Purpose | Tool | Install | Command |
|---------|------|---------|---------|
| Update check | dotnet outdated | `dotnet tool install -g dotnet-outdated` | `dotnet outdated` |
| Security audit | dotnet list package | Built-in | `dotnet list package --vulnerable` |
| Lock file | *.csproj | N/A | `dotnet restore` |
