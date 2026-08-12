#!/usr/bin/env bash
# ext — compile the optional C extension in place, for local development.
# Standalone: self-contained. This is the one verb that is specific to setuptools:
# compiled extensions have no declarative pyproject.toml equivalent, so they are
# declared in setup.py and built with build_ext.
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

command -v cc >/dev/null 2>&1 || die "no C compiler on PATH (macOS: xcode-select --install)"

log "building demo_setuptools._speedups in place"
DEMO_BUILD_EXT=1 "$PY" setup.py build_ext --inplace

"$PY" -c 'import demo_setuptools as d; print("C extension available:", d.HAS_C_EXTENSION)'
