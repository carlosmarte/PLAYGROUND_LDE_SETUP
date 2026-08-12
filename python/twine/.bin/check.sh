#!/usr/bin/env bash
# check — validate the built artifacts before anything is uploaded.
# Standalone: self-contained. `--strict` turns README rendering warnings into failures,
# which is the difference between catching a broken project page now and after release.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

ls dist/* >/dev/null 2>&1 || die "dist/ is empty — run ./.bin/build.sh first"

log "twine check --strict dist/*"
"$PY" -m twine check --strict dist/*
