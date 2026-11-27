#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

info "Checking build host for Evolution X / psyche"

require_linux
[[ "$(uname -m)" == "x86_64" ]] || die "x86_64 host required (found $(uname -m))"

for tool in git git-lfs curl python3 make gcc g++ zip unzip lz4 rsync ccache; do
  need_cmd "$tool"
done

if command -v repo >/dev/null 2>&1; then
  info "repo: $(command -v repo)"
else
  warn "repo not found; ./scripts/init.sh installs it into ~/.local/bin"
fi

mkdir -p "$(dirname "$EVO_TREE")"
PARENT="$(dirname "$EVO_TREE")"
while [[ ! -d "$PARENT" ]]; do
  PARENT="$(dirname "$PARENT")"
done
AVAIL_GB="$(df -Pk "$PARENT" | awk 'NR==2 {printf "%d", $4/1024/1024}')"
if (( AVAIL_GB < 250 )); then
  die "only ${AVAIL_GB} GiB free under $PARENT; need >= 250 GiB (400+ GiB recommended)"
elif (( AVAIL_GB < 400 )); then
  warn "${AVAIL_GB} GiB free; 400+ GiB recommended for ccache and a full build"
else
  info "disk: ${AVAIL_GB} GiB free"
fi

RAM_GB="$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)"
SWAP_GB="$(awk '/SwapTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)"
if (( RAM_GB < 16 )); then
  die "only ${RAM_GB} GiB RAM; 16 GiB minimum, 32 GiB recommended"
elif (( RAM_GB < 32 )); then
  warn "${RAM_GB} GiB RAM; 32 GiB recommended (${SWAP_GB} GiB swap detected)"
else
  info "memory: ${RAM_GB} GiB RAM, ${SWAP_GB} GiB swap"
fi

if (( RAM_GB < 32 && SWAP_GB < 16 )); then
  warn "add at least 16 GiB swap for a 16 GiB host (32 GiB total is a good target)"
fi

WATCHES="$(cat /proc/sys/fs/inotify/max_user_watches 2>/dev/null || echo 0)"
if (( WATCHES < 524288 )); then
  warn "fs.inotify.max_user_watches=$WATCHES; set it to 524288 for repo sync"
fi

info "cores: $(nproc --all), EVO_JOBS=${EVO_JOBS}"
info "tree:  $EVO_TREE"
info "lunch: $EVO_LUNCH (EVO_BUILD_TYPE=$EVO_BUILD_TYPE)"
info "Host check passed."
