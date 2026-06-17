#!/usr/bin/env bash
# format — prettier --write (+ eslint --fix if configured). Mutating.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
YARN="${YARN:-yarn}"

log "prettier --write"
"$YARN" prettier --write .
if [ -f eslint.config.mjs ] || [ -f eslint.config.js ]; then
  log "eslint --fix"
  "$YARN" eslint . --fix
fi
