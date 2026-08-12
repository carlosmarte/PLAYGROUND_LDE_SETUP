#!/usr/bin/env bash
# publish — build then upload dist/* with `flit publish`.
# Standalone: self-contained.
#   ./.bin/publish.sh           -> upload to PyPI
#   ./.bin/publish.sh --test    -> upload to TestPyPI (needs a [testpypi] section in ~/.pypirc)
# Credentials come from ~/.pypirc or the environment (FLIT_USERNAME / FLIT_PASSWORD —
# use __token__ + a PyPI API token — and FLIT_INDEX_URL). Nothing secret is stored here.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
FLIT="${FLIT:-flit}"
command -v "$FLIT" >/dev/null 2>&1 || FLIT="$VENV/bin/flit"

REPO_ARGS=()
case "${1:-}" in
  --test|-t) REPO_ARGS=(--repository testpypi); log "target: TestPyPI";;
  "")        log "target: PyPI";;
  *)         echo "usage: $0 [--test]" >&2; exit 2;;
esac

log "cleaning dist/"
rm -rf dist
log "flit publish (builds, then uploads)"
"$FLIT" publish ${REPO_ARGS[@]+"${REPO_ARGS[@]}"}
