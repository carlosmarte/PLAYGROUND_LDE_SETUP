#!/usr/bin/env bash
# lint — ruff check + format check (+ mypy if available).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
POETRY="${POETRY:-poetry}"

log "ruff check"
"$POETRY" run ruff check .
log "ruff format --check"
"$POETRY" run ruff format --check .
if "$POETRY" run python -c "import mypy" >/dev/null 2>&1; then
  log "mypy"
  "$POETRY" run mypy src
fi
