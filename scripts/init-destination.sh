#!/usr/bin/env bash
# init-destination.sh — one-click: configure a destination repo from openspec-store
# Maps every skill in openspec-store/skills/ to the destination as a read-only symlink/projection.
# Usage: ./scripts/init-destination.sh <dest-repo-path> [store-ref-sha]
set -euo pipefail

DEST="${1:?destination repo path required}"
STORE_REF="${2:-c840041c7c023a691bc05e5fdba40438d56bf8e7}"
STORE_URL="$(git remote get-url origin 2>/dev/null || echo "https://github.com/<org>/openspec-store.git")"
STORE_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# 1. Validate destination is a git repo
[ -d "$DEST/.git" ] || { echo "error: $DEST is not a git repo" >&2; exit 1; }

# 2. Re-project read-only artifacts from openspec-store@store_ref into destination
#    Uses the destination repo's scripts/sync.sh with OPENSPEC_SYNC=1; requires store_repo configured.
#    Falls back to a sibling opsx-sample-store-repo/scripts/sync.sh only if the
#    destination does not have its own sync script.
DEST_REL="$(cd "$DEST" && pwd)"
APP_REPO_SCRIPT="$DEST/scripts/sync.sh"
if [[ ! -x "$APP_REPO_SCRIPT" ]]; then
  APP_REPO_SCRIPT="$STORE_ROOT/../opsx-sample-store-repo/scripts/sync.sh"
fi
if [ -x "$APP_REPO_SCRIPT" ]; then
  OPENSPEC_SYNC=1 bash "$APP_REPO_SCRIPT" \
    --store-ref "$STORE_REF" \
    --store-repo "$STORE_URL" || true
else
  echo "warn: opsx-sample-store-repo/scripts/sync.sh not found; skipping projected re-projection" >&2
fi

# 3. Symlink every skill from openspec-store/skills/ to destination .opencode/skills
#    Uses relative symlinks so they work when DEST is a sibling of STORE_ROOT.
#    If a skill path already exists as a real directory/file (not a symlink),
#    remove it first so the symlink replaces it cleanly.
mkdir -p "$DEST/.opencode/skills" "$DEST/.claude/skills" "$DEST/.codex/skills"
for skill in "$STORE_ROOT/skills"/*/; do
  name="$(basename "$skill")"
  for target_dir in "$DEST/.opencode/skills" "$DEST/.claude/skills" "$DEST/.codex/skills"; do
    link="$target_dir/$name"
    # Remove existing non-symlink (or wrong symlink) before creating
    if [[ -L "$link" ]]; then
      current="$(readlink "$link")"
      if [[ "$current" == "../../../openspec-store/skills/$name" ]]; then
        continue  # already correct
      fi
      rm "$link"
    elif [[ -e "$link" ]]; then
      rm -rf "$link"
    fi
    ln -sfn "../../../openspec-store/skills/$name" "$link"
  done
  echo "symlinked skill: $name -> .opencode/skills, .claude/skills, .codex/skills"
done

# 4. Copy commands (read-only projection)
mkdir -p "$DEST/.opencode/commands"
cp -r "$STORE_ROOT/.opencode/commands/"* "$DEST/.opencode/commands/" 2>/dev/null || true

# 5. Copy schemas/openspec-flux
mkdir -p "$DEST/openspec/schemas/openspec-flux"
cp -r "$STORE_ROOT/schemas/openspec-flux/"* "$DEST/openspec/schemas/openspec-flux/" 2>/dev/null || true

# 6. Install pre-commit guard (blocks projected-path edits unless OPENSPEC_SYNC=1)
ln -sfn ../../.githooks/pre-commit "$DEST/.git/hooks/pre-commit"
chmod +x "$DEST/.git/hooks/pre-commit"

# 7. Install deps and verify (only if package.json exists)
if [ -f "$DEST/package.json" ]; then
  cd "$DEST"
  npm install
  npm test
  bin/openspec --version || true
fi

echo ""
echo "Skills mapped: $(ls "$DEST/.opencode/skills" | tr '\n' ' ')"
echo "Destination $DEST configured from openspec-store@$STORE_REF"
echo "Start: cd $DEST && /opsx-flux-explorer"
