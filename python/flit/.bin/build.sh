#!/usr/bin/env bash
# build — clean dist/ and build sdist + wheel with flit.
# Standalone: self-contained.
#   ./.bin/build.sh             -> sdist contains only what's needed to install (flit 4 default)
#   ./.bin/build.sh --use-vcs   -> sdist contains every checked-in file (needs git/hg)
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
FLIT="${FLIT:-flit}"
command -v "$FLIT" >/dev/null 2>&1 || FLIT="$VENV/bin/flit"

log "cleaning dist/"
rm -rf dist
log "flit build ${*:-}"
"$FLIT" build "$@"
ls -la dist
