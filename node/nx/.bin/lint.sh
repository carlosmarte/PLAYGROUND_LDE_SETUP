#!/usr/bin/env bash
# lint — Nx's built-in Prettier check across the workspace. Read-only.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "nx format:check --all"
node_modules/.bin/nx format:check --all
