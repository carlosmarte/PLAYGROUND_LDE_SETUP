#!/usr/bin/env bash
# setup — install Hatch (if missing) and create the project environments.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

if ! command -v "$HATCH" >/dev/null 2>&1; then
  if command -v pipx >/dev/null 2>&1; then
    log "installing hatch with pipx"; pipx install hatch
  elif command -v uv >/dev/null 2>&1; then
    log "installing hatch with uv"; uv tool install hatch
  else
    log "installing hatch with pip --user (pipx is the recommended installer)"
    python3 -m pip install --user hatch
  fi
  export PATH="$HOME/.local/bin:$PATH"
  command -v "$HATCH" >/dev/null 2>&1 || die "hatch still not on PATH; add \$HOME/.local/bin to PATH"
fi

log "creating the default environment"
"$HATCH" env create

log "done — run './.bin/test.sh' or 'make test'"
