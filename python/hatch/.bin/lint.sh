#!/usr/bin/env bash
# lint — ruff check + format check, read-only (hatch fmt --check).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

log "hatch fmt --check"
"$HATCH" fmt --check
