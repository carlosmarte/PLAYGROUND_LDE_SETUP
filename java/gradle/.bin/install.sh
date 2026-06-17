#!/usr/bin/env bash
# install — resolve/download all dependencies into the Gradle cache.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi

log "gradle dependencies"
"$GRADLE" --console=plain --quiet dependencies >/dev/null
