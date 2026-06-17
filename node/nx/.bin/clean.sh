#!/usr/bin/env bash
# clean — remove build artifacts and reset the Nx cache (keeps node_modules).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "removing build artifacts + caches"
rm -rf dist coverage .nyc_output ./*.tgz
[ -x node_modules/.bin/nx ] && node_modules/.bin/nx reset >/dev/null 2>&1 || true
log "clean"
