#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with Poetry.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
POETRY="${POETRY:-poetry}"

log "cleaning dist/"
rm -rf dist
log "poetry build"
"$POETRY" build
ls -la dist
