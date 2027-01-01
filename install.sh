#!/usr/bin/env bash
#
# install.sh — Interactive OpenSpec Store Installer
#
# Guides you through configuring a destination repo (e.g. opsx-sample-store-repo)
# from openspec-store, one question at a time. Validates every answer before
# moving on, then offers an interactive commit step.
#
# Usage:
#   ./install.sh                    # interactive mode (default)
#   ./install.sh --help             # show help
#   ./install.sh --non-interactive  # use defaults/env vars only
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Colours & helpers
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

ok()    { printf "${GREEN}✓${RESET} %s\n" "$*"; }
warn()  { printf "${YELLOW}⚠${RESET} %s\n" "$*"; }
err()   { printf "${RED}✗${RESET} %s\n" "$*" >&2; }
info()  { printf "${BLUE}ℹ${RESET} %s\n" "$*"; }
step()  { printf "\n${BOLD}==>${RESET} %s\n" "$*"; }

# ---------------------------------------------------------------------------
# Help
# ---------------------------------------------------------------------------
show_help() {
  cat <<EOF
${BOLD}install.sh — OpenSpec Store Interactive Installer${RESET}

${BOLD}SYNOPSIS${RESET}
  ./install.sh [--help|--non-interactive]

${BOLD}DESCRIPTION${RESET}
  Walks you through configuring a destination repo (the "execution plane")
  from openspec-store (the "control plane"), one question at a time.

  Each prompt shows an example value you can copy. Answers are validated
  before proceeding. At the end you can review everything and choose to
  commit or abort.

${BOLD}OPTIONS${RESET}
  --help             Show this help message and exit.
  --non-interactive  Skip prompts; read from environment variables or
                     defaults (useful for CI/automation).

${BOLD}ENVIRONMENT VARIABLES (non-interactive mode)${RESET}
  OPSPEC_DEST          Destination repo path (default: ../opsx-sample-store-repo)
  OPSPEC_STORE_REF     Pinned store SHA (40 or 64 hex chars)
  OPSPEC_COMMIT        "1" to auto-commit after configuring

${BOLD}EXAMPLE${RESET}
  cd openspec-store
  ./install.sh
  # Answer each prompt, review the summary, then choose commit or abort.

${BOLD}SEE ALSO${RESET}
  scripts/init-destination.sh   (non-interactive engine used under the hood)
  bin/openspec                  (OpenSpec CLI for doctor/validate)

EOF
}

# ---------------------------------------------------------------------------
# Validation helpers
# ---------------------------------------------------------------------------
is_valid_sha() {
  local ref="$1"
  [[ "$ref" =~ ^[0-9a-f]{40}$ || "$ref" =~ ^[0-9a-f]{64}$ ]]
}

is_valid_path() {
  local p="$1"
  [[ -n "$p" ]] && [[ -d "$p" ]]
}

prompt_with_example() {
  local var_name="$1"
  local question="$2"
  local example="$3"
  local validate_fn="$4"   # function name that returns 0 on valid
  local default="${5:-}"

  while true; do
    if [[ -n "$default" ]]; then
      printf "${BOLD}%s${RESET} (example: ${BLUE}%s${RESET}) [default: ${BLUE}%s${RESET}]: " \
        "$question" "$example" "$default"
    else
      printf "${BOLD}%s${RESET} (example: ${BLUE}%s${RESET}): " \
        "$question" "$example"
    fi
    # shellcheck disable=SC2162
    read -r answer
    answer="${answer:-$default}"

    if [[ -z "$answer" ]]; then
      err "Answer cannot be empty. Try again."
      continue
    fi

    if [[ -n "$validate_fn" ]]; then
      if ! "$validate_fn" "$answer"; then
        err "Invalid value: $answer. Try again."
        continue
      fi
    fi

    printf "${GREEN}✓${RESET} recorded: %s\n" "$answer"
    printf "%s" "$answer" > "/tmp/opencode_install_${var_name}"
    break
  done
}

confirm_action() {
  local question="$1"
  local default="${2:-n}"
  local suffix
  if [[ "$default" == "y" ]]; then
    suffix="(Y/n)"
  else
    suffix="(y/N)"
  fi
  printf "${BOLD}%s${RESET} ${YELLOW}%s${RESET}: " "$question" "$suffix"
  # shellcheck disable=SC2162
  read -r answer
  answer="${answer:-$default}"
  [[ "$answer" =~ ^[Yy]$ ]]
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
  NON_INTERACTIVE=0
  for arg in "$@"; do
    case "$arg" in
      --help|-h) show_help; exit 0 ;;
      --non-interactive) NON_INTERACTIVE=1 ;;
      *) err "Unknown argument: $arg"; show_help; exit 2 ;;
    esac
  done

  # ------------------------------------------------------------------
  # Step 0: Locate openspec-store (this script's repo)
  # ------------------------------------------------------------------
  STORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [[ ! -f "$STORE_ROOT/bin/openspec" ]]; then
    err "This script must be run from inside openspec-store (bin/openspec not found)."
    exit 1
  fi
  STORE_REF="$(cd "$STORE_ROOT" && git rev-parse HEAD 2>/dev/null || echo "")"
  if [[ -z "$STORE_REF" ]]; then
    err "openspec-store is not a git repo with a HEAD commit."
    exit 1
  fi
  ok "Control plane: openspec-store at $STORE_ROOT"
  ok "Store ref: $STORE_REF"

  # ------------------------------------------------------------------
  # Step 1: Destination repo path
  # ------------------------------------------------------------------
  step "Step 1 — Destination repo path"
  info "This is the repo you want to configure as an OpenSpec destination."
  info "It must already be a git repo."
  if [[ "$NON_INTERACTIVE" == "1" ]]; then
    DEST="${OPSPEC_DEST:-../opsx-sample-store-repo}"
    if ! is_valid_path "$DEST"; then
      err "OPSPEC_DEST is not a valid directory: $DEST"
      exit 1
    fi
  else
    prompt_with_example \
      DEST \
      "Destination repo path" \
      "/Users/you/projects/my-app-repo" \
      is_valid_path \
      "../opsx-sample-store-repo"
    DEST="$(cat /tmp/opencode_install_DEST)"
  fi
  DEST="$(cd "$DEST" && pwd)"
  ok "Destination: $DEST"

  # ------------------------------------------------------------------
  # Step 2: Store ref SHA
  # ------------------------------------------------------------------
  step "Step 2 — OpenSpec store ref (pinned SHA)"
  info "This is the commit SHA of openspec-store to pin in the destination."
  info "Every destination repo references the control plane by full SHA."
  if [[ "$NON_INTERACTIVE" == "1" ]]; then
    if [[ -z "${OPSPEC_STORE_REF:-}" ]]; then
      err "OPSPEC_STORE_REF is required in non-interactive mode."
      exit 1
    fi
    if ! is_valid_sha "$OPSPEC_STORE_REF"; then
      err "OPSPEC_STORE_REF '$OPSPEC_STORE_REF' is not a valid SHA (40 or 64 hex chars)."
      exit 1
    fi
    STORE_REF="$OPSPEC_STORE_REF"
  else
    while true; do
      printf "${BOLD}Store ref SHA${RESET} (example: ${BLUE}c4af454303264ebba8cc3ad71c2a323b6c651c086c064614bc4d4b65a9a74ea6${RESET}) [current: ${BLUE}%s${RESET}]: " "$STORE_REF"
      # shellcheck disable=SC2162
      read -r answer
      answer="${answer:-$STORE_REF}"
      if is_valid_sha "$answer"; then
        STORE_REF="$answer"
        break
      else
        err "Invalid SHA: '$answer'. Must be 40 or 64 lowercase hex characters."
      fi
    done
  fi
  ok "Store ref: $STORE_REF"

  # ------------------------------------------------------------------
  # Step 3: Review summary
  # ------------------------------------------------------------------
  step "Step 3 — Review"
  echo ""
  info "Control plane (source):   openspec-store"
  info "  Path:  $STORE_ROOT"
  info "  Ref:   $STORE_REF"
  echo ""
  info "Destination (target):"
  info "  Path:  $DEST"
  echo ""

  if [[ "$NON_INTERACTIVE" == "1" ]]; then
    if [[ "${OPSPEC_COMMIT:-0}" != "1" ]]; then
      info "Non-interactive mode: OPSPEC_COMMIT != 1, skipping commit."
      info "Run 'git commit' manually in $DEST when ready."
      exit 0
    fi
  else
    if ! confirm_action "Proceed with configuration and commit?" "n"; then
      info "Aborted. No changes committed."
      exit 0
    fi
  fi

  # ------------------------------------------------------------------
  # Step 4: Run init-destination.sh
  # ------------------------------------------------------------------
  step "Step 4 — Configuring destination repo"
  info "Running scripts/init-destination.sh ..."
  if ! bash "$STORE_ROOT/scripts/init-destination.sh" "$DEST" "$STORE_REF"; then
    err "init-destination.sh failed. See errors above."
    exit 1
  fi
  ok "Destination configured successfully."

  # ------------------------------------------------------------------
  # Step 4.5: Sync openspec/config.yaml store_ref
  # ------------------------------------------------------------------
  step "Step 4.5 — Sync openspec/config.yaml store_ref"
  CONFIG_YAML="$DEST/openspec/config.yaml"
  if [[ -f "$CONFIG_YAML" ]]; then
    info "Updating store_ref in openspec/config.yaml ..."
    sed -i '' "s/store_ref: [0-9a-f]*/store_ref: $STORE_REF/" "$CONFIG_YAML" 2>/dev/null || \
    sed -i "s/store_ref: [0-9a-f]*/store_ref: $STORE_REF/" "$CONFIG_YAML"
    ok "store_ref synced to $STORE_REF"
  else
    warn "openspec/config.yaml not found — skipping store_ref sync"
  fi

  # ------------------------------------------------------------------
  # Step 5: Validate
  # ------------------------------------------------------------------
  step "Step 5 — Validation"
  info "Running drift self-test ..."
  (cd "$DEST" && bash scripts/sync.sh --check) || {
    err "Drift self-test failed."
    exit 1
  }
  ok "Drift self-test passed."

  info "Running openspec doctor ..."
  (cd "$DEST" && bash "$STORE_ROOT/bin/openspec" doctor) || {
    err "openspec doctor failed."
    exit 1
  }
  ok "openspec doctor passed."

  info "Running openspec validate --all --strict ..."
  (cd "$DEST" && bash "$STORE_ROOT/bin/openspec" validate --all --strict) || {
    err "openspec validate failed."
    exit 1
  }
  ok "openspec validate --all --strict passed."

  # ------------------------------------------------------------------
  # Step 6: Commit
  # ------------------------------------------------------------------
  step "Step 6 — Commit"
  if [[ "$NON_INTERACTIVE" == "1" ]]; then
    COMMIT_ANSWER="y"
  else
    if ! confirm_action "Commit configured changes in destination repo?" "y"; then
      warn "Skipped commit. Changes are staged in $DEST — commit manually when ready."
      info "Next: cd $DEST && OPENSPEC_SYNC=1 git add -A && git commit"
      exit 0
    fi
  fi

  (cd "$DEST" && git add -A)
  COMMIT_MSG="chore(store): configure destination repo from openspec-store@$STORE_REF

Configures read-only projections from openspec-store:
- .opencode/rules -> openspec-store/rules
- .opencode/skills -> openspec-store/skills
- openspec/schemas/openspec-flux -> openspec-store/openspec/schemas/openspec-flux

Pins store_ref $STORE_REF (full SHA, no floating refs).
Installs pre-commit guard and snooze.json = {}."

  if (cd "$DEST" && OPENSPEC_SYNC=1 git -c user.email='architect@ops-local' -c user.name='Lead Solution Architect' commit -m "$COMMIT_MSG"); then
    ok "Committed successfully in $DEST."
  else
    err "Commit failed. See errors above."
    exit 1
  fi

  # ------------------------------------------------------------------
  # Done
  # ------------------------------------------------------------------
  step "Done — OpenSpec destination configured"
  echo ""
  ok "Control plane:  openspec-store@$STORE_REF"
  ok "Destination:    $DEST"
  ok "Status:         committed"
  echo ""
  info "Next steps:"
  info "  cd $DEST"
  info "  bin/openspec doctor          # relationship health"
  info "  bin/openspec validate --all --strict   # store structure"
  info "  /opsx-flux-explorer          # start an OpenSpec change"
  echo ""
}

main "$@"
