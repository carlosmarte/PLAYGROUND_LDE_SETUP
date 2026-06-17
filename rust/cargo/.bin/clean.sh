#!/usr/bin/env bash
# clean — remove build artifacts and the cargo target dir.
# Standalone: self-contained. Leaves the registry cache (~/.cargo/registry) intact.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

log "removing dist/ + cargo clean"
rm -rf dist
"$CARGO" clean
log "clean"
