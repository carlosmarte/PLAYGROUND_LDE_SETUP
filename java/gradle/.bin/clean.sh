#!/usr/bin/env bash
# clean — remove build output (build/) and the local .gradle cache dir.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi

log "removing build output + caches"
command -v "$GRADLE" >/dev/null 2>&1 && "$GRADLE" --console=plain --quiet clean || true
rm -rf build .gradle
log "clean"
