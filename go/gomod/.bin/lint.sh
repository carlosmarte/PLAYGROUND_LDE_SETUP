#!/usr/bin/env bash
# lint — gofmt formatting check + go vet (read-only; non-zero exit on problems).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"

log "gofmt -l (format check)"
unformatted="$(gofmt -l .)"
[ -z "$unformatted" ] || die "gofmt: files need formatting (run ./.bin/format.sh):"$'\n'"$unformatted"

log "go vet ./..."
"$GO" vet ./...
