#!/usr/bin/env bash
# install — fetch dependencies honoring Cargo.lock (exact, reproducible).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

log "cargo fetch --locked"
"$CARGO" fetch --locked
