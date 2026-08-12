#!/usr/bin/env bash
# publish — build, verify and upload dist/* to PyPI with Twine.
# Standalone: self-contained.
#   ./.bin/publish.sh           -> upload to PyPI
#   ./.bin/publish.sh --test    -> upload to TestPyPI
# In the automated flow CI runs this after `semantic-release version` has tagged the
# commit; run it by hand only when releasing outside CI.
# Credentials come from the environment / ~/.pypirc (TWINE_USERNAME, TWINE_PASSWORD,
# or __token__ + a PyPI API token). Nothing secret is stored in this repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="${PYTHON:-python3}"

REPO_ARGS=()
case "${1:-}" in
  --test|-t) REPO_ARGS=(--repository testpypi); log "target: TestPyPI";;
  "")        log "target: PyPI";;
  *)         echo "usage: $0 [--test]" >&2; exit 2;;
esac

log "building"
rm -rf dist build && "$PY" -m build
log "twine check --strict"
"$PY" -m twine check --strict dist/*
log "twine upload"
"$PY" -m twine upload ${REPO_ARGS[@]+"${REPO_ARGS[@]}"} dist/*
