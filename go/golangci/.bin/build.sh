#!/usr/bin/env bash
# build — clean dist/ and compile the example binary into dist/.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"

log "cleaning dist/"
rm -rf dist
log "go build -> dist/demo"
"$GO" build -o dist/demo ./cmd/demo
ls -la dist
