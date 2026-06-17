#!/usr/bin/env bash
# test — run the Rust test suite. Extra args are forwarded to `cargo test`.
# Standalone: self-contained.   e.g. ./.bin/test.sh greet -- --nocapture
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

log "cargo test ${*:-}"
"$CARGO" test "$@"
