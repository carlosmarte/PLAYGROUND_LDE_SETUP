#!/usr/bin/env bash
# test — run the pytest suite via .venv. Extra args forwarded to pytest.
# Standalone: self-contained.   e.g. ./.bin/test.sh -k smoke -q
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

log "pytest ${*:-}"
"$PY" -m pytest "$@"
