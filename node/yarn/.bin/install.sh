#!/usr/bin/env bash
# install — install deps exactly from yarn.lock (reproducible).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
YARN="${YARN:-yarn}"

if [ -f yarn.lock ]; then
  log "yarn install --immutable"
  "$YARN" install --immutable
else
  log "no lockfile yet — yarn install"
  "$YARN" install
fi
