#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with Hatch (hatchling backend).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

log "cleaning dist/"
rm -rf dist
log "hatch build"
"$HATCH" build
ls -la dist
