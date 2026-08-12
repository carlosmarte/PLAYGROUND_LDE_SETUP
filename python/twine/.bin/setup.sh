#!/usr/bin/env bash
# setup — create .venv and install the project plus the build/upload toolchain.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"

command -v "$PYTHON" >/dev/null 2>&1 || die "python3 not found"
[ -x "$VENV/bin/python" ] || { log "creating $VENV"; "$PYTHON" -m venv "$VENV"; }
PY="$VENV/bin/python"

log "upgrading pip"
"$PY" -m pip install --upgrade pip
log "installing project (editable) + dev extras (build, twine, keyring)"
"$PY" -m pip install -e ".[dev]"

log "done — run './.bin/test.sh' or 'make test'"
