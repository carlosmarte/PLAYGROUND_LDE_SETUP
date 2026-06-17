#!/usr/bin/env bash
# clean — remove build output (target/, project/target/).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

log "removing build output"
command -v "$SBT" >/dev/null 2>&1 && "$SBT" -batch clean || true
rm -rf target project/target project/project
log "clean"
