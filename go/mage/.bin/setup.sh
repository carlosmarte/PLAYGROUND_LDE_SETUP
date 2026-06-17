#!/usr/bin/env bash
# setup — verify Go, download modules, and install the Mage runner if missing.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"
MAGE="${MAGE:-mage}"

command -v "$GO" >/dev/null 2>&1 || die "go not found — install from https://go.dev/dl/ (or 'brew install go')"

log "downloading modules"
"$GO" mod download

if ! command -v "$MAGE" >/dev/null 2>&1; then
  log "installing mage (go install)"
  "$GO" install github.com/magefile/mage@latest
fi

log "done — run 'mage test' or './.bin/test.sh'"
