#!/usr/bin/env bash
# format — auto-format with ruff and apply safe lint fixes.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PIPX="${PIPX:-pipx}"
if command -v ruff >/dev/null 2>&1; then RUFF=(ruff); else RUFF=("$PIPX" run ruff); fi

log "ruff format"
"${RUFF[@]}" format .
log "ruff check --fix"
"${RUFF[@]}" check --fix .
