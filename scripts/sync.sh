#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tree
cd "$EVO_TREE"

info "Syncing Evolution X (jobs=$EVO_JOBS). A clean sync can take 30-90 minutes."
repo sync -c -j"$EVO_JOBS" --force-sync --no-clone-bundle --no-tags

"$REPO_ROOT/scripts/patch.sh"
"$REPO_ROOT/scripts/verify.sh"

info "Sync complete. Next: ./scripts/build.sh"
