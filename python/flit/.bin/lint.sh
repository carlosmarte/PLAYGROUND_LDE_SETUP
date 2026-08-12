#!/usr/bin/env bash
# lint — ruff check + format check (+ mypy if available).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
RUFF="$VENV/bin/ruff"; [ -x "$RUFF" ] || RUFF="ruff"

log "ruff check"
"$RUFF" check .
log "ruff format --check"
"$RUFF" format --check .
if "$VENV/bin/python" -c "import mypy" >/dev/null 2>&1; then
  log "mypy"
  "$VENV/bin/python" -m mypy src
fi
