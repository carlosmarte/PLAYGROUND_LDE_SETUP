#!/usr/bin/env bash
# install — install / sync dependencies from poetry.lock.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
POETRY="${POETRY:-poetry}"

log "poetry install (syncing to lockfile)"
"$POETRY" install --with dev --sync
