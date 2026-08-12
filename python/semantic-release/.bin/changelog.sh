#!/usr/bin/env bash
# changelog — regenerate CHANGELOG.md from the commit history.
# Standalone: self-contained. Content is inserted at the `insertion_flag` marker, so
# anything hand-written above it survives.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PSR="$VENV/bin/semantic-release"; [ -x "$PSR" ] || PSR="semantic-release"

log "semantic-release changelog"
"$PSR" changelog "$@"
