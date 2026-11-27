#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tree
require_linux

if [[ "$EVO_BUILD_TYPE" == "Official" ]]; then
  [[ -f "$EVO_TREE/vendor/evolution-priv/keys/keys.mk" ]] || die "Official build requested but keys are missing; run ./scripts/keys.sh"
fi

"$REPO_ROOT/scripts/verify.sh"

cd "$EVO_TREE"
export EVO_BUILD_TYPE
export USE_CCACHE=1
if command -v ccache >/dev/null 2>&1; then
  ccache -M 50G >/dev/null 2>&1 || warn "could not set ccache size"
fi

info "Sourcing build/envsetup.sh"
# shellcheck disable=SC1091
source build/envsetup.sh

info "lunch $EVO_LUNCH"
lunch "$EVO_LUNCH"

LOG="$EVO_TREE/out/build-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$EVO_TREE/out"
info "Building: m -j$EVO_JOBS evolution (log: $LOG)"
set -o pipefail
if ! m -j"$EVO_JOBS" evolution 2>&1 | tee "$LOG"; then
  die "build failed; inspect $LOG and docs/TROUBLESHOOTING.md"
fi

ZIP="$(find "$EVO_TREE/out/target/product/$EVO_DEVICE" -maxdepth 1 -type f -name 'EvolutionX-*.zip' -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2-)"
[[ -n "$ZIP" && -f "$ZIP" ]] || die "build finished but no EvolutionX zip was found"
unzip -tq "$ZIP" >/dev/null || die "zip integrity check failed: $ZIP"
sha256sum "$ZIP" | tee "$ZIP.sha256sum"

info "ROM: $ZIP ($(du -h "$ZIP" | cut -f1))"
info "SHA256: $(cut -d' ' -f1 "$ZIP.sha256sum")"
info "Next: ./scripts/ota.sh \"$ZIP\" https://your-host/$(basename "$ZIP") \"Your Name\" yourgithub"
