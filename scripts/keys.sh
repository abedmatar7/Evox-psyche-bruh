#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tree
KEYS="$EVO_TREE/vendor/evolution-priv/keys"

if [[ ! -d "$KEYS/.git" ]]; then
  info "Cloning Evolution X private keys template"
  git clone --depth=1 https://github.com/Evolution-X/vendor_evolution-priv_keys-template "$KEYS"
fi

if [[ -f "$KEYS/avb.pk8" ]]; then
  info "Signing keys already exist in $KEYS"
  exit 0
fi

info "Generating signing keys (this can take a minute)"
(cd "$KEYS" && ./keys.sh)

info "Keys generated in $KEYS"
info "Signed build: EVO_BUILD_TYPE=Official ./scripts/build.sh"
warn "Back up $KEYS and never commit it. Losing these keys breaks OTA updates."
