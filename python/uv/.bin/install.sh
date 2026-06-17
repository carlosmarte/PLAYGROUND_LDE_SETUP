#!/usr/bin/env bash
# install — resolve + install deps from pyproject/uv.lock (exact, reproducible).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
UV="${UV:-uv}"

log "uv sync"
"$UV" sync
