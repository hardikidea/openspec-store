#!/usr/bin/env bash
# init-destination.sh — replicate openspec-store into any destination repo.
#
# Makes openspec-store the single source of truth. A destination repo gets
# read-only projections of rules, skills, schemas, and commands, plus a pinned
# store_ref so it can be re-synced deterministically later.
#
# Usage:
#   ./scripts/init-destination.sh <dest-repo-path> [store-ref-sha]
#
# Examples:
#   ./scripts/init-destination.sh ../my-app-repo
#   ./scripts/init-destination.sh ../my-app-repo 25c512f83c9bcb7cf0a815174fa5de4d1665e3a44ebd6cb62ad68df97a225869
#
set -euo pipefail

DEST="${1:?destination repo path required}"
STORE_REF="${2:-}"
STORE_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOCK_FILE="$STORE_ROOT/lock.json"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log()  { echo "[init-destination] $*"; }
warn() { echo "[init-destination] warn: $*" >&2; }
err()  { echo "[init-destination] error: $*" >&2; exit 1; }

relpath() {
  python3 - "$1" "$2" <<'PY'
import os, sys
print(os.path.relpath(sys.argv[2], os.path.dirname(os.path.abspath(sys.argv[1]))))
PY
}

# Resolve store_ref: CLI arg > lock.json synced_at fallback > error
resolve_store_ref() {
  if [[ -n "$STORE_REF" ]]; then
    echo "$STORE_REF"
    return
  fi
  if command -v jq >/dev/null 2>&1 && [[ -f "$LOCK_FILE" ]]; then
    local ref
    ref="$(jq -r '.synced_at // empty' "$LOCK_FILE" 2>/dev/null || echo "")"
    if [[ -n "$ref" && "$ref" != "null" ]]; then
      echo "$ref"
      return
    fi
  fi
  err "store_ref not provided and lock.json has no synced_at. Pass a full 40-char SHA as the second argument."
}

STORE_REF="$(resolve_store_ref)"

# Validate SHA format (SHA-1: 40 hex chars, or SHA-256: 64 hex chars)
if ! echo "$STORE_REF" | grep -E '^[0-9a-f]{40}$|^[0-9a-f]{64}$' >/dev/null; then
  err "store_ref '$STORE_REF' is not a full SHA (40 or 64 hex chars). No floating refs allowed."
fi

# ---------------------------------------------------------------------------
# 1. Validate destination is a git repo
# ---------------------------------------------------------------------------
[ -d "$DEST/.git" ] || err "$DEST is not a git repo"

DEST_ABS="$(cd "$DEST" && pwd)"
log "Destination: $DEST_ABS"
log "Store ref:   $STORE_REF"
log "Store root:  $STORE_ROOT"

# ---------------------------------------------------------------------------
# 2. Create destination directory structure (non-destructive)
# ---------------------------------------------------------------------------
# Replace pre-existing symlinks and empty directories at projection targets.
# Real directories with content are left untouched — they belong to the
# destination. Empty directories are replaced with symlinks.
for target in \
  "$DEST_ABS/.opencode/rules" \
  "$DEST_ABS/.opencode/skills" \
  "$DEST_ABS/.opencode/commands" \
  "$DEST_ABS/.claude/commands" \
  "$DEST_ABS/.codex/commands" \
  "$DEST_ABS/openspec/schemas/openspec-flux"; do
  if [[ -L "$target" ]]; then
    rm "$target"
  elif [[ -d "$target" && -z "$(ls -A "$target" 2>/dev/null)" ]]; then
    rmdir "$target"
  fi
done

# Only create directories that don't exist; never wipe destination content.
mkdir -p "$DEST_ABS/.opencode/rules" \
         "$DEST_ABS/.opencode/skills" \
         "$DEST_ABS/openspec/schemas/openspec-flux" \
         "$DEST_ABS/openspec/changes" \
         "$DEST_ABS/openspec/changes/archive" \
         "$DEST_ABS/openspec/specs" \
         "$DEST_ABS/scripts" \
         "$DEST_ABS/.githooks"

log "Directory structure created."

# ---------------------------------------------------------------------------
# 3. Re-project rules (read-only symlink)
# ---------------------------------------------------------------------------
if [[ -d "$STORE_ROOT/rules" ]]; then
  if [[ -L "$DEST_ABS/.opencode/rules" ]]; then
    rm "$DEST_ABS/.opencode/rules"
  elif [[ -d "$DEST_ABS/.opencode/rules" && -z "$(ls -A "$DEST_ABS/.opencode/rules" 2>/dev/null)" ]]; then
    rmdir "$DEST_ABS/.opencode/rules"
  elif [[ -e "$DEST_ABS/.opencode/rules" && ! -L "$DEST_ABS/.opencode/rules" ]]; then
    warn "skipping rules projection — $DEST_ABS/.opencode/rules already exists as a real file/directory"
  fi
  if [[ ! -e "$DEST_ABS/.opencode/rules" ]]; then
    ln -s "$(relpath "$DEST_ABS/.opencode/rules" "$STORE_ROOT/rules")" "$DEST_ABS/.opencode/rules"
    log "Projected rules/ -> .opencode/rules (symlink)"
  fi
fi

# ---------------------------------------------------------------------------
# 4. Re-project skills (read-only symlinks)
# ---------------------------------------------------------------------------
if [[ -d "$STORE_ROOT/skills" ]]; then
  for skill_dir in "$STORE_ROOT/skills"/*/; do
    [[ -d "$skill_dir" ]] || continue
    name="$(basename "$skill_dir")"
    link="$DEST_ABS/.opencode/skills/$name"
    if [[ -L "$link" ]]; then rm "$link"; fi
    if [[ -e "$link" && ! -L "$link" ]]; then
      warn "skipping skill '$name' — $link already exists as a real file/directory"
      continue
    fi
    ln -s "$(relpath "$link" "$skill_dir")" "$link"
  done
  log "Projected skills/ -> .opencode/skills (symlinks)"
fi

# ---------------------------------------------------------------------------
# 5. Re-project schemas/openspec-flux (read-only symlink)
# ---------------------------------------------------------------------------
if [[ -d "$STORE_ROOT/openspec/schemas/openspec-flux" ]]; then
  if [[ -L "$DEST_ABS/openspec/schemas/openspec-flux" ]]; then
    rm "$DEST_ABS/openspec/schemas/openspec-flux"
  elif [[ -d "$DEST_ABS/openspec/schemas/openspec-flux" && -z "$(ls -A "$DEST_ABS/openspec/schemas/openspec-flux" 2>/dev/null)" ]]; then
    rmdir "$DEST_ABS/openspec/schemas/openspec-flux"
  elif [[ -e "$DEST_ABS/openspec/schemas/openspec-flux" && ! -L "$DEST_ABS/openspec/schemas/openspec-flux" ]]; then
    warn "skipping schema projection — $DEST_ABS/openspec/schemas/openspec-flux already exists as a real file/directory"
  fi
  if [[ ! -e "$DEST_ABS/openspec/schemas/openspec-flux" ]]; then
    ln -s "$(relpath "$DEST_ABS/openspec/schemas/openspec-flux" "$STORE_ROOT/openspec/schemas/openspec-flux")" "$DEST_ABS/openspec/schemas/openspec-flux"
    log "Projected openspec/schemas/openspec-flux -> openspec/schemas/openspec-flux (symlink)"
  fi
fi

# ---------------------------------------------------------------------------
# 6a. Project .opencode/commands (read-only symlink)
# ---------------------------------------------------------------------------
if [[ -d "$STORE_ROOT/.opencode/commands" ]]; then
  if [[ -L "$DEST_ABS/.opencode/commands" ]]; then
    rm "$DEST_ABS/.opencode/commands"
  elif [[ -d "$DEST_ABS/.opencode/commands" && -z "$(ls -A "$DEST_ABS/.opencode/commands" 2>/dev/null)" ]]; then
    rmdir "$DEST_ABS/.opencode/commands"
  elif [[ -e "$DEST_ABS/.opencode/commands" && ! -L "$DEST_ABS/.opencode/commands" ]]; then
    warn "skipping commands projection — $DEST_ABS/.opencode/commands already exists as a real file/directory"
  fi
  if [[ ! -e "$DEST_ABS/.opencode/commands" ]]; then
    ln -s "$(relpath "$DEST_ABS/.opencode/commands" "$STORE_ROOT/.opencode/commands")" "$DEST_ABS/.opencode/commands"
    log "Projected .opencode/commands -> openspec-store/.opencode/commands (symlink)"
  fi
fi

# ---------------------------------------------------------------------------
# 6b. Project .claude/commands (read-only symlink)
# ---------------------------------------------------------------------------
if [[ -d "$STORE_ROOT/.claude/commands" ]]; then
  if [[ -L "$DEST_ABS/.claude/commands" ]]; then
    rm "$DEST_ABS/.claude/commands"
  elif [[ -d "$DEST_ABS/.claude/commands" && -z "$(ls -A "$DEST_ABS/.claude/commands" 2>/dev/null)" ]]; then
    rmdir "$DEST_ABS/.claude/commands"
  elif [[ -e "$DEST_ABS/.claude/commands" && ! -L "$DEST_ABS/.claude/commands" ]]; then
    warn "skipping .claude/commands projection — $DEST_ABS/.claude/commands already exists as a real file/directory"
  fi
  if [[ ! -e "$DEST_ABS/.claude/commands" ]]; then
    ln -s "$(relpath "$DEST_ABS/.claude/commands" "$STORE_ROOT/.claude/commands")" "$DEST_ABS/.claude/commands"
    log "Projected .claude/commands -> openspec-store/.claude/commands (symlink)"
  fi
fi

# ---------------------------------------------------------------------------
# 6c. Project .codex/commands (read-only symlink)
# ---------------------------------------------------------------------------
if [[ -d "$STORE_ROOT/.codex/commands" ]]; then
  if [[ -L "$DEST_ABS/.codex/commands" ]]; then
    rm "$DEST_ABS/.codex/commands"
  elif [[ -d "$DEST_ABS/.codex/commands" && -z "$(ls -A "$DEST_ABS/.codex/commands" 2>/dev/null)" ]]; then
    rmdir "$DEST_ABS/.codex/commands"
  elif [[ -e "$DEST_ABS/.codex/commands" && ! -L "$DEST_ABS/.codex/commands" ]]; then
    warn "skipping .codex/commands projection — $DEST_ABS/.codex/commands already exists as a real file/directory"
  fi
  if [[ ! -e "$DEST_ABS/.codex/commands" ]]; then
    ln -s "$(relpath "$DEST_ABS/.codex/commands" "$STORE_ROOT/.codex/commands")" "$DEST_ABS/.codex/commands"
    log "Projected .codex/commands -> openspec-store/.codex/commands (symlink)"
  fi
fi

# ---------------------------------------------------------------------------
# 7. Write destination lock file (pinned store_ref)
# ---------------------------------------------------------------------------
cat > "$DEST_ABS/opencode-sync.lock.json" <<LOCK
{
  "version": 1,
  "repo": "$(basename "$DEST_ABS")",
  "plane": "execution",
  "store_repo": "$(git -C "$STORE_ROOT" remote get-url origin 2>/dev/null || echo "")",
  "store_ref": "$STORE_REF",
  "store_url": "$(git -C "$STORE_ROOT" remote get-url origin 2>/dev/null || echo "")",
  "artifacts_root": "artifacts/",
  "projections": [
    { "from": "openspec-store/rules", "to": ".opencode/rules", "read_only": true },
    { "from": "openspec-store/skills", "to": ".opencode/skills", "read_only": true },
    { "from": "openspec-store/openspec/schemas/openspec-flux", "to": "openspec/schemas/openspec-flux", "read_only": true },
    { "from": "openspec-store/.opencode/commands", "to": ".opencode/commands", "read_only": true },
    { "from": "openspec-store/.claude/commands", "to": ".claude/commands", "read_only": true },
    { "from": "openspec-store/.codex/commands", "to": ".codex/commands", "read_only": true }
  ],
  "integrity": {
    "no_floating_refs": true,
    "store_ref_is_sha": true,
    "no_artifacts_in_store": true
  }
}
LOCK
log "Wrote opencode-sync.lock.json (store_ref=$STORE_REF)"

# ---------------------------------------------------------------------------
# 8. Copy sync.sh into destination so it can re-sync later
# ---------------------------------------------------------------------------
if [[ -f "$STORE_ROOT/scripts/sync.sh" ]]; then
  cp "$STORE_ROOT/scripts/sync.sh" "$DEST_ABS/scripts/sync.sh"
  chmod +x "$DEST_ABS/scripts/sync.sh"
  log "Copied scripts/sync.sh (destination can run --check for drift)"
fi

# ---------------------------------------------------------------------------
# 9. Install pre-commit guard (blocks projected-path edits unless OPENSPEC_SYNC=1)
# ---------------------------------------------------------------------------
if [[ -f "$STORE_ROOT/.githooks/pre-commit" ]]; then
  mkdir -p "$DEST_ABS/.git/hooks"
  cp "$STORE_ROOT/.githooks/pre-commit" "$DEST_ABS/.git/hooks/pre-commit"
  chmod +x "$DEST_ABS/.git/hooks/pre-commit"
  log "Installed pre-commit guard."
else
  warn "No .githooks/pre-commit found in store; skipping pre-commit install."
fi

# ---------------------------------------------------------------------------
# 10. Create .habit-hooks/snooze.json = {} on destination
# ---------------------------------------------------------------------------
mkdir -p "$DEST_ABS/.habit-hooks"
if [[ ! -f "$DEST_ABS/.habit-hooks/snooze.json" ]]; then
  echo '{ }' > "$DEST_ABS/.habit-hooks/snooze.json"
  log "Created .habit-hooks/snooze.json = {}"
fi

# ---------------------------------------------------------------------------
# 11. Create starter AGENTS.md snippet for destination (optional reference)
# ---------------------------------------------------------------------------
if [[ ! -f "$DEST_ABS/AGENTS.md" ]]; then
  cat > "$DEST_ABS/AGENTS.md" <<AGENTS
# AGENTS.md — destination repo (replicated from openspec-store@$STORE_REF)

## Source of truth
All rules, skills, and schemas originate in openspec-store and are projected
read-only into this repo via scripts/init-destination.sh. Never edit
.opencode/, openspec/schemas/, or .opencode/ directly.

## Projections (read-only)
- .opencode/rules -> openspec-store/rules
- .opencode/skills -> openspec-store/skills
- openspec/schemas/openspec-flux -> openspec-store/openspec/schemas/openspec-flux

## Store ref (pinned SHA)
- store_ref: $STORE_REF
- Re-sync: scripts/sync.sh --check

## Change artifacts (live here, never in openspec-store)
- Active:   openspec/changes/<change-id>/
- Archived: openspec/changes/archive/<date>-<change-id>/
- Specs:    openspec/specs/

## Rules
See .opencode/rules/core.md (projected from openspec-store/rules/core.md).
AGENTS
  log "Created AGENTS.md."
fi

log ""
log "Destination $DEST_ABS configured from openspec-store@$STORE_REF"
log "Next: cd $DEST_ABS && /openspec explore"
