#!/usr/bin/env bash
# lint — ruff check + format check. Uses the pipx-installed ruff, else ephemeral `pipx run`.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PIPX="${PIPX:-pipx}"
if command -v ruff >/dev/null 2>&1; then RUFF=(ruff); else RUFF=("$PIPX" run ruff); fi

log "ruff check"
"${RUFF[@]}" check .
log "ruff format --check"
"${RUFF[@]}" format --check .
