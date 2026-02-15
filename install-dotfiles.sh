#!/usr/bin/env bash
set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/tylerkeyes/dotfiles.git}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
STOW_TARGET="${STOW_TARGET:-$HOME}"

log() {
  printf '[dotfiles-installer] %s\n' "$*"
}

fail() {
  printf '[dotfiles-installer] ERROR: %s\n' "$*" >&2
  exit 1
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

ensure_prerequisites() {
  has_cmd git || fail "git is required but not available."
  has_cmd stow || fail "stow is required but not available."
}

sync_dotfiles_repo() {
  if [[ -d "${DOTFILES_DIR}/.git" ]]; then
    log "Updating existing dotfiles repo at ${DOTFILES_DIR}"
    git -C "${DOTFILES_DIR}" remote set-url origin "${DOTFILES_REPO}" >/dev/null 2>&1 || true
    if ! git -C "${DOTFILES_DIR}" pull --ff-only; then
      fail "Failed to update ${DOTFILES_DIR}. Resolve local git state, then rerun."
    fi
    return
  fi

  if [[ -e "${DOTFILES_DIR}" ]]; then
    local backup_dir
    backup_dir="${DOTFILES_DIR}.backup.$(date +%Y%m%d%H%M%S)"
    mv "${DOTFILES_DIR}" "${backup_dir}"
    log "Backed up existing path to ${backup_dir}"
  fi

  log "Cloning dotfiles repo into ${DOTFILES_DIR}"
  git clone --depth=1 "${DOTFILES_REPO}" "${DOTFILES_DIR}" >/dev/null
}

run_stow_shared() {
  [[ -d "${DOTFILES_DIR}/shared" ]] || fail "Expected package directory not found: ${DOTFILES_DIR}/shared"
  (
    cd "${DOTFILES_DIR}"
    stow -R --target="${STOW_TARGET}" shared
  )
  log "Applied stow package: shared"
}

main() {
  ensure_prerequisites
  sync_dotfiles_repo
  run_stow_shared

  log "Done. Dotfiles are installed in ${DOTFILES_DIR} and shared is stowed to ${STOW_TARGET}."
  log "Run additional packages manually as needed (for example: work, personal)."
}

main "$@"
