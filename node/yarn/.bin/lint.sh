#!/usr/bin/env bash
# lint — prettier --check (+ eslint if configured). Read-only.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
YARN="${YARN:-yarn}"

log "prettier --check"
"$YARN" prettier --check .
if [ -f eslint.config.mjs ] || [ -f eslint.config.js ]; then
  log "eslint"
  "$YARN" eslint .
fi
