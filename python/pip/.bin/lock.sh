#!/usr/bin/env bash
# lock — pin dependencies into requirements.txt with pip-tools (pip-compile).
# Standalone: self-contained. Resolves [project] + [dev] from pyproject.toml.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

log "pip-compile (with dev extra) -> requirements.txt"
"$PY" -m piptools compile --extra dev --output-file requirements.txt pyproject.toml
log "wrote requirements.txt"
