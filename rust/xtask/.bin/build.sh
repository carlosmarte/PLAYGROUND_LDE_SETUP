#!/usr/bin/env bash
# build — clean dist/ and compile the example release binary into dist/.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

log "cleaning dist/"
rm -rf dist
log "cargo build --release -> dist/demo"
"$CARGO" build --release
mkdir -p dist
cp target/release/demo dist/demo
ls -la dist
