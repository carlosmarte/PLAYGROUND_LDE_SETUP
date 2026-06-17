#!/usr/bin/env bash
# test — run the project's test target via Nx (node --test under the hood).
# Standalone: self-contained.   Extra args are forwarded to the target.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "nx test demo ${*:-}"
node_modules/.bin/nx test demo "$@"
