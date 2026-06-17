#!/usr/bin/env bash
# lint — ruff check + format check (+ mypy if available).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
UV="${UV:-uv}"

log "ruff check"
"$UV" run ruff check .
log "ruff format --check"
"$UV" run ruff format --check .
if "$UV" run python -c "import mypy" >/dev/null 2>&1; then
  log "mypy"
  "$UV" run mypy src
fi
