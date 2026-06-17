#!/usr/bin/env bash
# install — install deps exactly from package-lock.json (reproducible).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
NPM="${NPM:-npm}"

if [ -f package-lock.json ]; then
  log "npm ci"
  "$NPM" ci
else
  log "no lockfile yet — npm install"
  "$NPM" install
fi
