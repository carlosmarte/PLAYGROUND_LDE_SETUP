#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel.
# Standalone: self-contained. During a real release semantic-release runs this itself,
# via build_command in pyproject.toml — this verb is the manual equivalent.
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
