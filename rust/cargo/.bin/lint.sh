#!/usr/bin/env bash
# lint — rustfmt format check + clippy (read-only; non-zero exit on problems).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

log "cargo fmt --check"
"$CARGO" fmt --all -- --check
log "cargo clippy (-D warnings)"
"$CARGO" clippy --all-targets -- -D warnings
