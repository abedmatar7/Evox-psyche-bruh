#!/usr/bin/env bash
# Shared configuration and helpers. Source this file; do not execute it.
# shellcheck shell=bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
export REPO_ROOT

# AOSP tree. Override with EVO_TREE=/path/to/tree.
export EVO_TREE="${EVO_TREE:-$HOME/evolutionx-psyche}"

# Evolution X manifest (cnb = Android 17).
export EVO_MANIFEST_URL="${EVO_MANIFEST_URL:-https://github.com/Evolution-X/manifest}"
export EVO_MANIFEST_BRANCH="${EVO_MANIFEST_BRANCH:-cnb}"

# lunch lineage_psyche-cp2a-userdebug
export EVO_PRODUCT="${EVO_PRODUCT:-lineage_psyche}"
export EVO_TARGET_RELEASE="${EVO_TARGET_RELEASE:-cp2a}"
export EVO_VARIANT="${EVO_VARIANT:-userdebug}"
export EVO_LUNCH="${EVO_LUNCH:-${EVO_PRODUCT}-${EVO_TARGET_RELEASE}-${EVO_VARIANT}}"

# Unofficial uses AOSP test keys. Official requires ./scripts/keys.sh.
export EVO_BUILD_TYPE="${EVO_BUILD_TYPE:-Unofficial}"
EVO_JOBS="${EVO_JOBS:-$(nproc --all 2>/dev/null || echo 8)}"
export EVO_JOBS

export EVO_DEVICE="${EVO_DEVICE:-psyche}"
export EVO_DEVICE_PATH="$EVO_TREE/device/xiaomi/psyche"

die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
need_cmd() { command -v "$1" >/dev/null 2>&1 || die "missing command: $1"; }

require_linux() {
  [[ "$(uname -s)" == "Linux" ]] || die "AOSP builds require Linux (native or WSL2). Current OS: $(uname -s)"
}

require_tree() {
  [[ -d "$EVO_TREE/.repo" ]] || die "no repo checkout at $EVO_TREE; run ./scripts/init.sh first"
}

require_git_identity() {
  git config --get user.name >/dev/null || die "git user.name is not set; run: git config --global user.name \"Your Name\""
  git config --get user.email >/dev/null || die "git user.email is not set; run: git config --global user.email \"you@example.com\""
}
