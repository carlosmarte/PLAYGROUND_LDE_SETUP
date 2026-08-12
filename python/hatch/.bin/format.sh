#!/usr/bin/env bash
# format — auto-format and apply safe lint fixes (hatch fmt).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

log "hatch fmt"
"$HATCH" fmt
