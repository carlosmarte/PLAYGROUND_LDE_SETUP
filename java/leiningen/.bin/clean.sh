#!/usr/bin/env bash
# clean — remove build output (target/) and the generated pom.xml.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

log "removing build output"
command -v "$LEIN" >/dev/null 2>&1 && "$LEIN" clean || true
rm -rf target pom.xml
log "clean"
