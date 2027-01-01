#!/usr/bin/env bash
#
# scripts/openspec-context.sh — prints working context for resolved OpenSpec root.
#
# Usage:
#   scripts/openspec-context
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STORE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

exec "$STORE_ROOT/bin/openspec" context
