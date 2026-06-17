#!/usr/bin/env bash
# setup — create .venv, upgrade pip, install the project + dev tools (editable).
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"

command -v "$PYTHON" >/dev/null 2>&1 || die "python3 is required"

if [ ! -x "$VENV/bin/python" ]; then
  log "creating virtualenv at $VENV"
  "$PYTHON" -m venv "$VENV"
fi
PY="$VENV/bin/python"

log "upgrading pip + installing build/publish tooling"
"$PY" -m pip install --upgrade pip
"$PY" -m pip install --upgrade pip-tools build twine

log "installing project + dev extras (editable)"
"$PY" -m pip install -e ".[dev]"

log "done — activate with: source $VENV/bin/activate"
