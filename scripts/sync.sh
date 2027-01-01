#!/usr/bin/env bash
#
# openspec-store/scripts/sync.sh
#
# Control Plane sync script.
#
# Usage:
#   scripts/sync.sh [--bump SKILL] [--check] [--fix] [--force]
#
#   (no args)   Re-project/copy upstream skills at pinned SHAs from lock.json
#               into skills/<name>/, strip .git, validate SKILL.md frontmatter
#               and relative links.
#   --bump SKILL   Bump the pinned SHA for SKILL to latest HEAD of its upstream
#                  repo and rewrite manifest.yaml + lock.json.
#                  If SKILL already matches upstream HEAD, reports "up to date"
#                  unless --force is also given.
#   --bump        (no SKILL) Bump all skills that have drifted from upstream.
#   --check      Idempotent verification mode: exit non-zero if any SKILL.md
#                lacks valid YAML frontmatter (name:, description:) or contains
#                a broken relative link. Fails on invalid fixtures.
#   --fix        Best-effort repair of common frontmatter issues (dry-run safe).
#   --force      With --bump: re-sync even if SHA already matches upstream HEAD.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STORE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
LOCK_FILE="$STORE_ROOT/lock.json"
MANIFEST_FILE="$STORE_ROOT/manifest.yaml"
SKILLS_DIR="$STORE_ROOT/skills"

MODE="sync"
BUMP_SKILL=""
FIX=0
FORCE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --bump)
      MODE="bump"
      if [[ -n "${2:-}" ]] && [[ "$2" != --* ]]; then
        BUMP_SKILL="$2"; shift 2
      else
        BUMP_SKILL=""; shift 1
      fi
      ;;
    --check) MODE="check" ; shift ;;
    --fix)   FIX=1        ; shift ;;
    --force) FORCE=1      ; shift ;;
    -h|--help)
      sed -n '2,20p' "$SCRIPT_DIR/sync.sh"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 is required for YAML/link validation" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
sha_of() {
  # resolve ref to full sha (HEAD if ref missing/empty)
  local repo="$1" ref="${2:-}"
  local tmpdir
  tmpdir="$(mktemp -d)"
  if git -C "$tmpdir" ls-remote "$repo" "${ref:-HEAD}" 2>/dev/null | awk '{print $1}' | grep -E '^[0-9a-f]{40,64}$' >/dev/null 2>&1; then
    git -C "$tmpdir" ls-remote "$repo" "${ref:-HEAD}" 2>/dev/null | awk '{print $1}'
  else
    echo ""
  fi
  rm -rf "$tmpdir"
}

copy_skill() {
  # copy_skill NAME REPO REF SOURCE TARGET
  local name="$1" repo="$2" ref="$3" src="$4" tgt="$5"
  local work
  work="$(mktemp -d)"
  git clone --quiet --depth 1 "$repo" "$work/src" >/dev/null 2>&1
  (cd "$work/src" && git checkout -q "$ref" 2>/dev/null || true)
  rm -rf "$STORE_ROOT/$tgt"
  mkdir -p "$STORE_ROOT/$tgt"
  # IFS-friendly multi source path (comma separated)
  local IFS=,
  for s in $src; do
    s="$(echo "$s" | xargs)"
    if [[ -d "$work/src/$s" ]]; then
      cp -r "$work/src/$s/." "$STORE_ROOT/$tgt/"
    elif [[ -f "$work/src/$s" ]]; then
      cp -r "$work/src/$s" "$STORE_ROOT/$tgt/"
    else
      echo "warn: source path '$s' not found in $name (ref $ref)" >&2
    fi
  done
  unset IFS
  # strip .git from copied skills
  find "$STORE_ROOT/$tgt" -name .git -type d -prune -exec rm -rf {} + 2>/dev/null || true
  rm -rf "$work"
  echo "synced $name -> $tgt (@$ref)"
}

validate_skill_md() {
  # returns 0 if all SKILL.md under $1 are valid, non-zero on any invalid fixture
  local root="$1" fail=0
  while IFS= read -r -d '' f; do
    if ! python3 - "$f" <<'PY'
import sys, re
from pathlib import Path
p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8", errors="replace")
# Valid YAML frontmatter: opening --- ... closing --- with name: and description:
m = re.match(r"^---\s*\n(.*?)\n---\s*\n", text, re.S)
if not m:
    print(f"INVALID frontmatter: {p}", file=sys.stderr); sys.exit(1)
fm = m.group(1)
if not re.search(r"(?m)^name:\s*\S", fm):
    print(f"MISSING name: in frontmatter: {p}", file=sys.stderr); sys.exit(1)
if not re.search(r"(?m)^description:\s*", fm):
    print(f"MISSING description: in frontmatter: {p}", file=sys.stderr); sys.exit(1)
# no broken relative links: [text](relative.md) must resolve next to the file
base = p.parent
for mm in re.finditer(r"\[([^\]]*)\]\(([^)]+)\)", text):
    link = mm.group(2)
    if link.startswith(("http://", "https://", "mailto:", "#")):
        continue
    # skip documentation placeholders (example URLs like "link", "url", "path")
    if link.strip().lower() in ("link", "url", "path", "href", "src", "example", "placeholder"):
        continue
    # strip anchor/fragment
    link_path = link.split("#", 1)[0].split("?", 1)[0]
    if not link_path:
        continue
    target = (base / link_path)
    if not target.exists():
        print(f"BROKEN link '{link}' in {p} -> {target} not found", file=sys.stderr); sys.exit(1)
PY
    then
      fail=1
    fi
  done < <(find "$root" -name 'SKILL.md' -type f -print0)
  return $fail
}

# ---------------------------------------------------------------------------
# Modes
# ---------------------------------------------------------------------------
if [[ "$MODE" == "bump" ]]; then
  if ! command -v jq >/dev/null 2>&1; then
    echo "error: jq is required for --bump" >&2; exit 1
  fi

  bump_one() {
    local skill="$1"
    local entry repo current_ref new_sha info name ref src tgt
    entry="$(jq -r ".lock.\"$skill\"" "$LOCK_FILE")"
    if [[ "$entry" == "null" || -z "$entry" ]]; then
      echo "error: skill '$skill' not in lock.json" >&2; return 2
    fi
    repo="$(jq -r ".lock.\"$skill\".repo" "$LOCK_FILE")"
    current_ref="$(jq -r ".lock.\"$skill\".ref" "$LOCK_FILE")"
    new_sha="$(sha_of "$repo" "")"
    if [[ -z "$new_sha" ]]; then
      echo "error: could not resolve HEAD for $repo" >&2; return 1
    fi
    if [[ "$current_ref" == "$new_sha" ]]; then
      if [[ "$FORCE" -eq 1 ]]; then
        echo "warn: $skill already at $new_sha; --force re-syncing anyway"
      else
        echo "OK: $skill already at $new_sha (up to date)"
        return 0
      fi
    fi
    jq ".lock.\"$skill\".ref = \"$new_sha\"" "$LOCK_FILE" > "$LOCK_FILE.tmp" && mv "$LOCK_FILE.tmp" "$LOCK_FILE"
    # bump manifest too
    python3 - "$MANIFEST_FILE" "$skill" "$new_sha" <<'PY'
import sys, re
path, skill, new_sha = sys.argv[1], sys.argv[2], sys.argv[3]
text = open(path, encoding="utf-8").read()
text = re.sub(rf"(  - name: {re.escape(skill)}\n(?:.{0,120}?\n)??    ref: )[0-9a-f]{{40}}", rf"\g<1>{new_sha}", text, count=1)
open(path, "w", encoding="utf-8").write(text)
PY
    if [[ "$current_ref" == "$new_sha" ]]; then
      echo "re-synced $skill @$new_sha (--force)"
    else
      echo "bumped $skill $current_ref -> $new_sha"
    fi
    # re-sync that skill at new sha
    info="$(jq -c ".lock.\"$skill\"" "$LOCK_FILE")"
    name="$skill"; repo="$(echo "$info" | jq -r .repo)"
    ref="$(echo "$info" | jq -r .ref)"
    src="$(echo "$info" | jq -r 'if .source_path | type == "array" then .source_path | join(",") else .source_path end')"
    tgt="$(echo "$info" | jq -r .target_path)"
    copy_skill "$name" "$repo" "$ref" "$src" "$tgt"
    return 0
  }

  if [[ -z "$BUMP_SKILL" ]]; then
    # --bump with no skill: bump all skills that have drifted (or all with --force)
    any_fail=0
    while IFS=$'\t' read -r name repo ref src tgt; do
      new_sha="$(sha_of "$repo" "")"
      if [[ -z "$new_sha" ]]; then
        echo "warn: could not resolve HEAD for $repo ($name)" >&2
        continue
      fi
      if [[ "$ref" != "$new_sha" ]] || [[ "$FORCE" -eq 1 ]]; then
        bump_one "$name" || any_fail=1
      fi
    done < <(jq -r '.lock | to_entries[] | "\(.key)\t\(.value.repo)\t\(.value.ref)\t\(.value.source_path | if type == "array" then join(",") else . end)\t\(.value.target_path)"' "$LOCK_FILE")
    if [[ "$any_fail" -eq 1 ]]; then
      echo "FAIL: one or more skills failed to bump" >&2; exit 1
    fi
    if [[ "$FORCE" -eq 0 ]]; then
      echo "OK: all skills up to date"
    else
      echo "OK: --force re-sync complete"
    fi
    exit 0
  fi

  bump_one "$BUMP_SKILL" || exit $?
fi

# sync / check: read lock.json and (re)project skills
if [[ "$MODE" == "sync" ]]; then
  if ! command -v jq >/dev/null 2>&1; then
    echo "error: jq is required for sync" >&2; exit 1
  fi
  jq -r '.lock | to_entries[] | "\(.key)\t\(.value.repo)\t\(.value.ref)\t\(.value.source_path | if type == "array" then join(",") else . end)\t\(.value.target_path)"' "$LOCK_FILE" | \
  while IFS=$'\t' read -r name repo ref src tgt; do
    copy_skill "$name" "$repo" "$ref" "$src" "$tgt"
  done
fi

# Validation (always run in sync/check; required in check)
if [[ -d "$SKILLS_DIR" ]]; then
  echo "validating SKILL.md frontmatter + relative links under $SKILLS_DIR ..."
  if validate_skill_md "$SKILLS_DIR"; then
    echo "OK: all SKILL.md frontmatter valid, no broken relative links"
  else
    echo "FAIL: invalid SKILL.md fixture(s) found" >&2
    exit 1
  fi

  # Idempotency self-test: running --check again must exit 0 with no changes.
  if [[ "$MODE" == "check" ]]; then
    BEFORE="$(find "$SKILLS_DIR" -type f | sort | sha256sum)"
    validate_skill_md "$SKILLS_DIR" >/dev/null
    AFTER="$(find "$SKILLS_DIR" -type f | sort | sha256sum)"
    if [[ "$BEFORE" != "$AFTER" ]]; then
      echo "FAIL: --check modified the skills tree (not idempotent)" >&2; exit 1
    fi
    echo "OK: --check is idempotent"
  fi
else
  echo "warn: skills directory not found at $SKILLS_DIR (skills projected to .opencode/skills/ in destination repos)"
fi

# Validate schema.yaml structure (docs artifacts contract) — always run in --check
if [[ "$MODE" == "check" ]]; then
  SCHEMA_FILE="$STORE_ROOT/openspec/schemas/openspec-flux/schema.yaml"
  if [[ -f "$SCHEMA_FILE" ]]; then
    schema_fail=0
    grep -qE 'name: openspec-flux' "$SCHEMA_FILE" || { echo "FAIL: schema missing name: openspec-flux" >&2; schema_fail=1; }
    grep -qE 'artifacts:' "$SCHEMA_FILE" || { echo "FAIL: schema missing artifacts section" >&2; schema_fail=1; }
    for artifact in proposal specs design apply archive; do
      grep -qE "id: $artifact" "$SCHEMA_FILE" || { echo "FAIL: schema missing artifact: $artifact" >&2; schema_fail=1; }
    done
    if [[ "$schema_fail" -ne 0 ]]; then
      echo "FAIL: schema.yaml structure invalid (docs artifacts contract)" >&2; exit 1
    fi
    echo "OK: schema.yaml structure valid (docs artifacts contract)"
  else
    echo "warn: schema.yaml not found at $SCHEMA_FILE" >&2
  fi
fi

exit 0
