#!/usr/bin/env bash
# install — install deps exactly from pnpm-lock.yaml (reproducible).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PNPM="${PNPM:-pnpm}"

if [ -f pnpm-lock.yaml ]; then
  log "pnpm install --frozen-lockfile"
  "$PNPM" install --frozen-lockfile
else
  log "no lockfile yet — pnpm install"
  "$PNPM" install
fi
