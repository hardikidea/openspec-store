#!/usr/bin/env bash
#
# scripts/openspec-doctor.sh — checks registration, metadata, and Git state
# for the resolved OpenSpec root.
#
# Usage:
#   scripts/openspec-doctor
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STORE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

exec "$STORE_ROOT/bin/openspec" doctor
