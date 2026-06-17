#!/usr/bin/env bash
# test — run the Go test suite. Extra args are forwarded to `go test`.
# Standalone: self-contained.   e.g. ./.bin/test.sh -run Greet -v
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"

log "go test ./... ${*:-}"
"$GO" test ./... "$@"
