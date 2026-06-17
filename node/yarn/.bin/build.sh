#!/usr/bin/env bash
# build — clean dist/ and pack a publishable tarball with yarn.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
YARN="${YARN:-yarn}"

log "cleaning dist/"
rm -rf dist && mkdir -p dist
log "yarn pack -> dist/"
"$YARN" pack --out 'dist/%s-%v.tgz'
ls -la dist
