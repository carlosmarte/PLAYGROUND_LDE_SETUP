#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with PyPA `build`.
# Standalone: self-contained. Twine never builds; this is the step that does.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

log "cleaning dist/"
rm -rf dist build
log "python -m build"
"$PY" -m build
ls -la dist
