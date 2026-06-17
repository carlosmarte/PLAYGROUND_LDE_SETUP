#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with an ephemeral `pipx run build`.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PIPX="${PIPX:-pipx}"

log "cleaning dist/"
rm -rf dist
log "pipx run build"
"$PIPX" run build
ls -la dist
