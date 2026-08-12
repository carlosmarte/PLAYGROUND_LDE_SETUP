#!/usr/bin/env bash
# setup — install Flit (if missing), create .venv, and symlink-install the project.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"

[ -x "$VENV/bin/python" ] || { log "creating $VENV"; "$PYTHON" -m venv "$VENV"; }

FLIT="${FLIT:-flit}"
if ! command -v "$FLIT" >/dev/null 2>&1; then
  if command -v pipx >/dev/null 2>&1; then
    log "installing flit with pipx"; pipx install flit; export PATH="$HOME/.local/bin:$PATH"
  else
    log "installing flit into $VENV (pipx is the recommended installer)"
    "$VENV/bin/python" -m pip install --upgrade --quiet flit
  fi
fi
command -v "$FLIT" >/dev/null 2>&1 || FLIT="$VENV/bin/flit"
[ -x "$FLIT" ] || command -v "$FLIT" >/dev/null 2>&1 || die "flit still not found"

# --symlink = editable-style install; --deps develop pulls the dev/doc/test extras.
log "flit install --symlink --deps develop -> $VENV"
"$FLIT" install --python "$VENV/bin/python" --symlink --deps develop

log "done — run './.bin/test.sh' or 'make test'"
