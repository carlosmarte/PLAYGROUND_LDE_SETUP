#!/usr/bin/env bash
# format — Nx's built-in Prettier write across the workspace. Mutating.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "nx format:write --all"
node_modules/.bin/nx format:write --all
