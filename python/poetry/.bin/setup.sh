#!/usr/bin/env bash
# setup — install Poetry (if missing), pin in-project venvs, install all deps.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
POETRY="${POETRY:-poetry}"

command -v "$PYTHON" >/dev/null 2>&1 || die "python3 is required"

if ! command -v "$POETRY" >/dev/null 2>&1; then
  log "installing Poetry (official installer)"
  curl -sSL https://install.python-poetry.org | "$PYTHON" -
  export PATH="$HOME/.local/bin:$PATH"
  command -v "$POETRY" >/dev/null 2>&1 || die "poetry still not on PATH; add \$HOME/.local/bin to PATH"
fi

log "configuring in-project virtualenv (.venv)"
"$POETRY" config virtualenvs.in-project true --local

log "installing project + dev dependencies"
"$POETRY" install --with dev

log "done — run './.bin/test.sh' or 'make test'"
