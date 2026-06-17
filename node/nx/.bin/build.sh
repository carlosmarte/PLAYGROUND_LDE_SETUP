#!/usr/bin/env bash
# build — run the project's build target via Nx (packs a tarball into dist/).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "nx build demo"
node_modules/.bin/nx build demo
ls -la dist
