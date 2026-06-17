#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with uv.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
UV="${UV:-uv}"

log "cleaning dist/"
rm -rf dist
log "uv build"
"$UV" build
ls -la dist
