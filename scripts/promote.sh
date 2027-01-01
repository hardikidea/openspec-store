#!/usr/bin/env bash
#
# openspec-store/scripts/promote.sh
#
# Promote changes from openspec-store (control plane) to destination repos
# (execution plane). All edits to rules, skills, or schemas originate in
# openspec-store and are promoted via this script: PR -> merge -> re-sync.
#
# Usage:
#   scripts/promote.sh <destination-repo> <change-id>
#
# Steps:
#   1. Validate the change artifacts under openspec/changes/<change-id>/
#   2. Create a branch in the destination repo
#   3. Apply the change artifacts to the destination repo
#   4. Open a PR (or print PR instructions)
#   5. After merge, re-sync via scripts/sync.sh
#
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "usage: $0 <destination-repo> <change-id>" >&2
  exit 2
fi

DEST_REPO="$1"
CHANGE_ID="$2"
STORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHANGE_DIR="$STORE_ROOT/openspec/changes/$CHANGE_ID"

if [[ ! -d "$CHANGE_DIR" ]]; then
  echo "error: change directory not found: $CHANGE_DIR" >&2
  exit 1
fi

# Validate change artifacts exist
for artifact in proposal.md spec.md design.md tasks.md change.json; do
  if [[ ! -f "$CHANGE_DIR/$artifact" ]]; then
    echo "error: missing artifact $artifact in $CHANGE_DIR" >&2
    exit 1
  fi
done

echo "=== Promote change $CHANGE_ID to $DEST_REPO ==="
echo "1. Validating change artifacts in $CHANGE_DIR ..."
echo "   OK: all required artifacts present"

echo ""
echo "2. To promote, create a branch in $DEST_REPO and apply:"
echo "   git -C $DEST_REPO checkout -b promote/$CHANGE_ID"
echo "   cp -r $CHANGE_DIR/. $DEST_REPO/openspec/changes/$CHANGE_ID/"

echo ""
echo "3. Open a PR from promote/$CHANGE_ID to main in $DEST_REPO."
echo "   After merge, re-sync:"
echo "   scripts/sync.sh --check"

echo ""
echo "=== Promotion ready for $CHANGE_ID ==="