#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tree

python3 - "$REPO_ROOT/local_manifests/evolution_psyche.xml" "$EVO_TREE" <<'PY'
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

manifest, tree = sys.argv[1], sys.argv[2]
root = ET.parse(manifest).getroot()
errors = []

for project in root.findall("project"):
    path = project.get("path")
    rev = project.get("revision")
    if not path or not rev:
        continue
    repo_dir = os.path.join(tree, path)
    if not os.path.exists(os.path.join(repo_dir, ".git")):
        errors.append(f"missing checkout: {path}")
        print(f"{'MISSING':8} {path:36} -")
        continue
    try:
        actual = subprocess.check_output(
            ["git", "-C", repo_dir, "rev-parse", "HEAD"],
            text=True,
            stderr=subprocess.DEVNULL,
        ).strip()
    except subprocess.CalledProcessError:
        errors.append(f"git rev-parse failed: {path}")
        print(f"{'ERROR':8} {path:36} -")
        continue
    print(f"{'OK' if actual == rev else 'MISMATCH':8} {path:36} {actual[:12]}")
    if actual != rev:
        errors.append(f"{path}: expected {rev}, got {actual}")

if errors:
    print("\n".join(errors), file=sys.stderr)
    sys.exit(1)
PY

DEVICE="$EVO_TREE/device/xiaomi/psyche"
for f in \
  "$DEVICE/device.mk" \
  "$DEVICE/lineage_psyche.mk" \
  "$EVO_TREE/vendor/xiaomi/psyche/psyche-vendor.mk" \
  "$EVO_TREE/vendor/xiaomi/camera/miuicamera.mk" \
  "$EVO_TREE/kernel/xiaomi/sm8250/arch/arm64/configs/vendor/xiaomi/psyche.config"; do
  [[ -f "$f" ]] || die "missing required file: $f"
done

if grep -qF 'vendor/lineage-priv/keys/keys.mk' "$DEVICE/device.mk"; then
  die "compatibility patch is not applied; run ./scripts/patch.sh"
fi

info "Pinned projects and required files verified."
