#!/usr/bin/env bash
# publish — build, verify, then upload dist/* with Twine.
# Standalone: self-contained.
#   ./.bin/publish.sh                  -> upload to PyPI
#   ./.bin/publish.sh --test           -> upload to TestPyPI
#   ./.bin/publish.sh --skip-existing  -> tolerate files already on the index
# Credentials come from keyring / ~/.pypirc / TWINE_USERNAME + TWINE_PASSWORD
# (use __token__ + a PyPI API token). Nothing secret is stored in this repo.
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

UPLOAD_ARGS=()
target="PyPI"
for arg in "$@"; do
  case "$arg" in
    --test|-t)        UPLOAD_ARGS+=(--repository testpypi); target="TestPyPI";;
    --skip-existing)  UPLOAD_ARGS+=(--skip-existing);;
    --attestations)   UPLOAD_ARGS+=(--attestations);;
    *) echo "usage: $0 [--test] [--skip-existing] [--attestations]" >&2; exit 2;;
  esac
done
log "target: $target"

log "building"
rm -rf dist build && "$PY" -m build
log "twine check --strict"
"$PY" -m twine check --strict dist/*

[ -n "${TWINE_PASSWORD:-}" ] || [ -f "$HOME/.pypirc" ] \
  || warn "no token in the environment and no ~/.pypirc — twine will prompt (or use keyring)"

log "twine upload"
"$PY" -m twine upload ${UPLOAD_ARGS[@]+"${UPLOAD_ARGS[@]}"} dist/*
