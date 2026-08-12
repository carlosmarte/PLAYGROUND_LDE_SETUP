#!/usr/bin/env bash
# install — (re)install the project + dev dependencies into .venv, symlinked.
# Standalone: self-contained. Assumes flit and the venv already exist (see setup.sh).
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
FLIT="${FLIT:-flit}"
command -v "$FLIT" >/dev/null 2>&1 || FLIT="$VENV/bin/flit"

log "flit install --symlink --deps develop"
"$FLIT" install --python "$VENV/bin/python" --symlink --deps develop
