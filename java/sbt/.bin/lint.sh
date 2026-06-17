#!/usr/bin/env bash
# lint — scalafmt format check (sbt-scalafmt). Read-only.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

log "sbt scalafmtCheckAll"
"$SBT" -batch scalafmtCheckAll
