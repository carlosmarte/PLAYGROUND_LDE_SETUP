#!/usr/bin/env bash
# build — clean dist/ and pack a publishable tarball with pnpm.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PNPM="${PNPM:-pnpm}"

log "cleaning dist/"
rm -rf dist && mkdir -p dist
log "pnpm pack -> dist/"
"$PNPM" pack --pack-destination dist
ls -la dist
