#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with PyPA `build` (setuptools backend).
# Standalone: self-contained.
#   ./.bin/build.sh              -> pure-Python wheel (py3-none-any)
#   DEMO_BUILD_EXT=1 ./.bin/build.sh -> wheel with the compiled C extension (platform tag)
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"
export DEMO_BUILD_EXT="${DEMO_BUILD_EXT:-}"

log "cleaning dist/ build/"
rm -rf dist build
log "python -m build  [DEMO_BUILD_EXT=${DEMO_BUILD_EXT:-<off>}]"
"$PY" -m build
ls -la dist
