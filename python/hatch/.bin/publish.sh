#!/usr/bin/env bash
# publish — build then upload dist/* with `hatch publish`.
# Standalone: self-contained.
#   ./.bin/publish.sh           -> upload to PyPI
#   ./.bin/publish.sh --test    -> upload to TestPyPI
# Credentials come from the environment (HATCH_INDEX_USER / HATCH_INDEX_AUTH — use
# __token__ + a PyPI API token) or the interactive prompt. Nothing secret is stored here.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

REPO_ARGS=()
case "${1:-}" in
  --test|-t) REPO_ARGS=(-r test); log "target: TestPyPI";;
  "")        log "target: PyPI";;
  *)         echo "usage: $0 [--test]" >&2; exit 2;;
esac

log "building"
rm -rf dist && "$HATCH" build
log "hatch publish"
"$HATCH" publish ${REPO_ARGS[@]+"${REPO_ARGS[@]}"}
