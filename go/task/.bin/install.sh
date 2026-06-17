#!/usr/bin/env bash
# install — download + verify module dependencies (exact, reproducible).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"

log "go mod download"
"$GO" mod download
log "go mod verify"
"$GO" mod verify
