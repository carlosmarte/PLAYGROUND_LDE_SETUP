#!/usr/bin/env bash
# format — auto-format with ruff and apply safe lint fixes.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
UV="${UV:-uv}"

log "ruff format"
"$UV" run ruff format .
log "ruff check --fix"
"$UV" run ruff check --fix .
