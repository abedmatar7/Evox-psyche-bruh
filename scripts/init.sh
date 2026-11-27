#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_linux
require_git_identity
need_cmd git
need_cmd curl
need_cmd python3
need_cmd git-lfs

if ! command -v repo >/dev/null 2>&1; then
  info "Installing repo launcher into ${HOME}/.local/bin"
  mkdir -p "${HOME}/.local/bin"
  curl -fsSL "${REPO_URL:-https://storage.googleapis.com/git-repo-downloads/repo}" -o "${HOME}/.local/bin/repo"
  chmod a+x "${HOME}/.local/bin/repo"
  export PATH="${HOME}/.local/bin:${PATH}"
fi

mkdir -p "$EVO_TREE"
cd "$EVO_TREE"

if [[ -d .repo ]]; then
  info "Existing repo checkout found; refreshing the local manifest only"
  CURRENT_BRANCH="$(git -C .repo/manifests rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
  if [[ -n "$CURRENT_BRANCH" && "$CURRENT_BRANCH" != "$EVO_MANIFEST_BRANCH" ]]; then
    warn "manifest branch is $CURRENT_BRANCH, expected $EVO_MANIFEST_BRANCH"
    warn "use a separate EVO_TREE for a different branch"
  fi
else
  info "repo init -u $EVO_MANIFEST_URL -b $EVO_MANIFEST_BRANCH"
  repo init -u "$EVO_MANIFEST_URL" -b "$EVO_MANIFEST_BRANCH" --git-lfs
fi

mkdir -p .repo/local_manifests
install -m 0644 "$REPO_ROOT/local_manifests/evolution_psyche.xml" .repo/local_manifests/evolution_psyche.xml
info "local manifest installed: .repo/local_manifests/evolution_psyche.xml"

if [[ "${1:-}" == "--sync" ]]; then
  "$REPO_ROOT/scripts/sync.sh"
fi

info "Next: ./scripts/sync.sh"
