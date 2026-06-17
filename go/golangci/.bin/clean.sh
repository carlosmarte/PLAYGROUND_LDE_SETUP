#!/usr/bin/env bash
# clean — remove build artifacts and clear the Go test cache.
# Standalone: self-contained. Leaves the module cache ($GOPATH/pkg/mod) intact.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"

log "removing dist/ + clearing test cache"
rm -rf dist
"$GO" clean -testcache
log "clean"
