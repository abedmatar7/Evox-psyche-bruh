#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tree
DEVICE="$EVO_TREE/device/xiaomi/psyche"
PATCH="$REPO_ROOT/patches/0001-psyche-remove-lineage-keys-include.patch"

[[ -d "$DEVICE/.git" ]] || die "device tree missing: $DEVICE (run ./scripts/sync.sh)"
[[ -f "$DEVICE/device.mk" ]] || die "device.mk missing in $DEVICE"

if ! grep -qF 'vendor/lineage-priv/keys/keys.mk' "$DEVICE/device.mk"; then
  info "compatibility patch already applied"
  exit 0
fi

info "Applying: make signing keys optional (drop hardcoded Lineage keys path)"
git -C "$DEVICE" apply --check "$PATCH" || die "patch does not apply cleanly; the device tree changed upstream"
git -C "$DEVICE" apply "$PATCH"

if grep -qF 'vendor/lineage-priv/keys/keys.mk' "$DEVICE/device.mk"; then
  die "patch did not remove the keys include"
fi
info "Patched $DEVICE/device.mk"
