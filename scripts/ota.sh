#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

if [[ $# -lt 2 ]]; then
  cat >&2 <<'EOF'
Usage: ./scripts/ota.sh <EvolutionX-*.zip> <https://download-url> [maintainer] [github]

Example:
  ./scripts/ota.sh \
    out/target/product/psyche/EvolutionX-17.0-20261127-psyche-12.4-Unofficial.zip \
    https://downloads.example.com/psyche/EvolutionX-17.0-20261127-psyche-12.4-Unofficial.zip \
    "Your Name" yourgithub

The JSON is written to ota/psyche.json and is ready to serve to the Updater app.
EOF
  exit 2
fi

ZIP="$1"
URL="$2"
MAINTAINER="${3:-${EVO_MAINTAINER:-YOUR_NAME}}"
GITHUB="${4:-${EVO_GITHUB:-YOUR_GITHUB}}"

[[ -f "$ZIP" ]] || die "zip not found: $ZIP"
[[ "$URL" == https://* ]] || die "download URL must start with https://"

OUT="$REPO_ROOT/ota/psyche.json"
mkdir -p "$REPO_ROOT/ota"

python3 - "$ZIP" "$URL" "$MAINTAINER" "$GITHUB" "$OUT" <<'PY'
import hashlib
import json
import os
import re
import sys
import time

zip_path, url, maintainer, github, out = sys.argv[1:6]
name = os.path.basename(zip_path)
pattern = r"EvolutionX-(?P<android>\d+\.\d+)-\d{8}-psyche-(?P<version>[0-9.]+(?:-Vanilla)?)-(?P<type>Unofficial|Official)\.zip$"
match = re.match(pattern, name)
if not match:
    sys.exit(f"unexpected zip name: {name}")

sha256 = hashlib.sha256()
md5 = hashlib.md5()
with open(zip_path, "rb") as handle:
    for chunk in iter(lambda: handle.read(8 * 1024 * 1024), b""):
        sha256.update(chunk)
        md5.update(chunk)

entry = {
    "maintainer": maintainer,
    "currently_maintained": True,
    "oem": "Xiaomi",
    "device": "12X",
    "filename": name,
    "download": url,
    "timestamp": int(time.time()),
    "md5": md5.hexdigest(),
    "sha256": sha256.hexdigest(),
    "size": os.path.getsize(zip_path),
    "version": match.group("version"),
    "buildtype": os.environ.get("EVO_VARIANT", "userdebug"),
    "forum": "",
    "firmware": "",
    "paypal": "",
    "github": github,
    "initial_installation_images": ["boot", "dtbo", "vendor_boot"],
}

with open(out, "w", encoding="utf-8") as handle:
    json.dump({"response": [entry]}, handle, indent=2)
    handle.write("\n")
print(out)
PY

info "OTA JSON written: $OUT"
info "Upload the zip, then serve this JSON from your OTA endpoint."
