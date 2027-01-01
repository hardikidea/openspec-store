#!/usr/bin/env bash
#
# scripts/lifecycle-actions.sh — list lifecycle actions configured for each hook.
#
# Reads the `lifecycle:` block from openspec/config.yaml and lists actions
# without executing them. Supports --at <hook> to filter by hook.
#
# Usage:
#   scripts/lifecycle-actions [--at <hook>]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STORE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

HOOK_FILTER=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --at) HOOK_FILTER="${2:-}"; shift 2 ;;
    -h|--help)
      sed -n '2,20p' "$SCRIPT_DIR/lifecycle-actions.sh"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

exec "$STORE_ROOT/bin/openspec" lifecycle actions "${HOOK_FILTER:+--at}" "${HOOK_FILTER:-}"
