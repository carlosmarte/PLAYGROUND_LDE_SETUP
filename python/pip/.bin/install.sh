#!/usr/bin/env bash
# install — (re)install deps into .venv. If requirements.txt exists (from pip-compile),
# sync to it exactly; otherwise install the project's [dev] extras editable.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

if [ -f requirements.txt ]; then
  log "pip-sync requirements.txt"
  "$PY" -m piptools sync requirements.txt
  "$PY" -m pip install -e . --no-deps
else
  log "pip install -e .[dev]"
  "$PY" -m pip install -e ".[dev]"
fi
