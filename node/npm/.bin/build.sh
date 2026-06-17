#!/usr/bin/env bash
# build — clean dist/ and pack a publishable tarball with npm.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
NPM="${NPM:-npm}"

log "cleaning dist/"
rm -rf dist && mkdir -p dist
log "npm pack -> dist/"
"$NPM" pack --pack-destination dist
ls -la dist
