#!/usr/bin/env bash
# clean — remove build artifacts and tool caches (keeps node_modules + .yarn/cache).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "removing build artifacts + caches"
rm -rf dist coverage .nyc_output node_modules/.cache .turbo ./*.tgz
log "clean"
