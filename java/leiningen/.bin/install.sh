#!/usr/bin/env bash
# install — resolve/download all dependencies into the local ~/.m2 cache.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

log "lein deps"
"$LEIN" deps
