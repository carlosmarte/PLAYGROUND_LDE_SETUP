#!/usr/bin/env bash
# install — create/sync the project environment from pyproject.toml.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

log "hatch env create"
"$HATCH" env create
