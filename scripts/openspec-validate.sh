#!/usr/bin/env bash
#
# scripts/openspec-validate.sh — validates changes and specs for structural
# issues (delta specs, task checkboxes, archive merge preflight, lifecycle config).
#
# Usage:
#   scripts/openspec-validate [--all --strict]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STORE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

exec "$STORE_ROOT/bin/openspec" validate "$@"
