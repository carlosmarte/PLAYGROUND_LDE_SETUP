#!/usr/bin/env bash
# setup — create .venv and install the project (editable) plus the dev toolchain.
# Standalone: self-contained; safe to re-run (idempotent).
# Set DEMO_BUILD_EXT=1 to compile the optional C extension during the install.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"
export DEMO_BUILD_EXT="${DEMO_BUILD_EXT:-}"

command -v "$PYTHON" >/dev/null 2>&1 || die "python3 not found"
[ -x "$VENV/bin/python" ] || { log "creating $VENV"; "$PYTHON" -m venv "$VENV"; }
PY="$VENV/bin/python"

log "upgrading pip + build tooling"
"$PY" -m pip install --upgrade pip setuptools build twine

log "installing project (editable) + dev extras  [DEMO_BUILD_EXT=${DEMO_BUILD_EXT:-<off>}]"
"$PY" -m pip install -e ".[dev]"

log "done — run './.bin/test.sh' or 'make test'"
