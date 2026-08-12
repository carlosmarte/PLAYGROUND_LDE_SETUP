#!/usr/bin/env bash
# install — reinstall the project + dev dependencies into .venv (editable).
# Standalone: self-contained. DEMO_BUILD_EXT=1 also compiles the C extension.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"
export DEMO_BUILD_EXT="${DEMO_BUILD_EXT:-}"

log "pip install -e .[dev]  [DEMO_BUILD_EXT=${DEMO_BUILD_EXT:-<off>}]"
"$PY" -m pip install -e ".[dev]"
