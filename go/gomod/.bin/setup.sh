#!/usr/bin/env bash
# setup — verify Go, then download module dependencies. Safe to re-run (idempotent).
# Standalone: self-contained.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"

command -v "$GO" >/dev/null 2>&1 || die "go not found — install from https://go.dev/dl/ (or 'brew install go')"

log "downloading modules"
"$GO" mod download

log "done — run './.bin/test.sh' or 'make test'"
