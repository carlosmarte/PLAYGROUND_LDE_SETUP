#!/usr/bin/env bash
# test — run Node's built-in test runner. Extra args are forwarded.
# Standalone: self-contained.   e.g. ./.bin/test.sh --test-name-pattern greet
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "node --test ${*:-}"
node --test "$@"
